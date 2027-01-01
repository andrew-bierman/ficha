#!/usr/bin/env python3
"""Validate Ficha App Store Connect metadata, AppIcon catalog, and XcodeGen release settings."""
from __future__ import annotations

import json
import plistlib
import re
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"
ASC_LIMITS = {
    "subtitle": 30,
    "keywords": 100,
    "promotional_text": 170,
    "description": 4000,
}
# Versions already submitted to Apple on any platform. Never ship another build under one of these:
# when you submit a version, add it here and bump MARKETING_VERSION in project.yml in the same change.
SUBMITTED_VERSIONS = ("0.1.0",)
REQUIRED_PROJECT_YML_FRAGMENTS = (
    "INFOPLIST_KEY_ITSAppUsesNonExemptEncryption: NO",
    "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad:",
    "INFOPLIST_KEY_UISupportedInterfaceOrientations_iPhone:",
    "NSExtensionPointIdentifier: com.apple.widgetkit-extension",
    # Declared as entitlement properties so `xcodegen generate` cannot write empty entitlements.
    "- group.com.biermancollective.ficha",
    '"ENABLE_APP_SANDBOX[sdk=macosx*]": YES',
    '"ENABLE_OUTGOING_NETWORK_CONNECTIONS[sdk=macosx*]": YES',
)


def png_info(path: Path) -> tuple[int, int, int]:
    """Return (width, height, color_type) from a PNG IHDR chunk without external dependencies."""
    data = path.read_bytes()
    if len(data) < 26 or data[:8] != PNG_SIGNATURE or data[12:16] != b"IHDR":
        raise ValueError(f"Not a valid PNG file: {path}")
    width, height, _bit_depth, color_type = struct.unpack(">IIBB", data[16:26])
    return width, height, color_type


def validate_asc_submit(root: Path) -> list[str]:
    problems: list[str] = []
    asc_path = root / ".github/asc-submit.json"
    project_path = root / "project.yml"
    if not asc_path.is_file():
        return [f"Missing {asc_path.relative_to(root)}"]
    try:
        asc = json.loads(asc_path.read_text(encoding="utf-8"))
    except ValueError as err:
        return [f"Invalid JSON in .github/asc-submit.json: {err}"]

    bundle_id = str(asc.get("bundle_id") or "").strip()
    if not bundle_id:
        problems.append("asc-submit.json: missing bundle_id")
    elif project_path.is_file():
        project_text = project_path.read_text(encoding="utf-8")
        if f"PRODUCT_BUNDLE_IDENTIFIER: {bundle_id}" not in project_text:
            problems.append(f"asc-submit.json: bundle_id {bundle_id!r} not found in project.yml")

    if not str(asc.get("content_rights") or "").strip():
        problems.append("asc-submit.json: missing content_rights")

    age_preset = str((asc.get("age_rating") or {}).get("preset") or "").strip()
    if not age_preset:
        problems.append("asc-submit.json: missing age_rating.preset")

    platforms = asc.get("platforms") or {}
    for platform in ("ios", "macos"):
        if platform not in platforms:
            problems.append(f"asc-submit.json: missing platform {platform!r}")

    metadata = asc.get("metadata") or {}
    for field, limit in ASC_LIMITS.items():
        value = str(metadata.get(field) or "").strip()
        if not value:
            problems.append(f"asc-submit.json: metadata.{field} is empty")
        elif len(value) > limit:
            problems.append(
                f"asc-submit.json: metadata.{field} length {len(value)} exceeds ASC limit {limit}"
            )

    for url_field in ("privacy_url", "support_url"):
        value = str(metadata.get(url_field) or "").strip()
        if not value.startswith("https://"):
            problems.append(f"asc-submit.json: metadata.{url_field} must start with https://")

    if not str(metadata.get("copyright") or "").strip():
        problems.append("asc-submit.json: metadata.copyright is empty")

    screenshots_dir = str(asc.get("screenshots_dir") or "").strip()
    screenshots_root: Path | None = None
    if not screenshots_dir:
        problems.append("asc-submit.json: missing screenshots_dir")
    else:
        candidate = (root / screenshots_dir).resolve()
        try:
            candidate.relative_to(root.resolve())
        except ValueError:
            problems.append(f"asc-submit.json: screenshots_dir escapes repository root: {screenshots_dir}")
        else:
            if not candidate.is_dir():
                problems.append(f"asc-submit.json: screenshots_dir not found: {screenshots_dir}")
            else:
                screenshots_root = candidate

    for platform, config in sorted(platforms.items()):
        if not isinstance(config, dict):
            continue
        for slot, category in sorted((config.get("screenshots") or {}).items()):
            if not str(category or "").strip():
                problems.append(
                    f"asc-submit.json: platform {platform!r} screenshot slot {slot!r} has no ASC category"
                )
                continue
            if screenshots_root is None:
                continue
            slot_dir = screenshots_root / slot
            if not slot_dir.is_dir():
                problems.append(
                    f"asc-submit.json: missing screenshot directory for {platform}/{slot}: {screenshots_dir}/{slot}"
                )
            elif not any(slot_dir.glob("*.png")):
                problems.append(
                    f"asc-submit.json: screenshot directory has no PNG files for {platform}/{slot}: {screenshots_dir}/{slot}"
                )

    return problems


def validate_app_icons(root: Path) -> list[str]:
    problems: list[str] = []
    iconset = root / "Apps/FichaApp/Assets.xcassets/AppIcon.appiconset"
    contents_path = iconset / "Contents.json"
    if not contents_path.is_file():
        return ["Missing Apps/FichaApp/Assets.xcassets/AppIcon.appiconset/Contents.json"]

    try:
        contents = json.loads(contents_path.read_text(encoding="utf-8"))
    except ValueError as err:
        return [f"Invalid JSON in AppIcon Contents.json: {err}"]

    images = contents.get("images") or []
    if not images:
        return ["AppIcon Contents.json has no image entries"]

    referenced: set[str] = set()
    for entry in images:
        filename = entry.get("filename")
        if not filename:
            problems.append(f"AppIcon entry missing filename: {entry}")
            continue
        if filename in referenced:
            problems.append(f"AppIcon duplicate reference: {filename}")
        referenced.add(filename)
        png_path = iconset / filename
        if not png_path.is_file():
            problems.append(f"AppIcon missing file: {filename}")
            continue

        match = re.fullmatch(r"(\d+)x(\d+)", str(entry.get("size") or ""))
        scale_str = str(entry.get("scale") or "1x")
        scale_match = re.fullmatch(r"(\d+)x", scale_str)
        if not match or not scale_match:
            problems.append(f"AppIcon invalid size/scale for {filename}: {entry.get('size')} @ {scale_str}")
            continue

        scale = int(scale_match.group(1))
        expected_size = (int(match.group(1)) * scale, int(match.group(2)) * scale)
        try:
            width, height, color_type = png_info(png_path)
        except ValueError as err:
            problems.append(str(err))
            continue

        if (width, height) != expected_size:
            problems.append(
                f"AppIcon {filename}: dimensions {(width, height)} do not match expected {expected_size}"
            )

        # App Store Connect rejects iOS app icons containing an alpha channel (color_type 4 or 6).
        if is_ios_app_icon(entry) and color_type in (4, 6):
            problems.append(
                f"AppIcon {filename}: iOS icon must be opaque (no alpha channel), got PNG color_type={color_type}"
            )

    for png in sorted(iconset.glob("*.png")):
        if png.name not in referenced:
            problems.append(f"AppIcon unreferenced PNG file: {png.name}")

    return problems


def is_ios_app_icon(entry: dict) -> bool:
    """Return true for iOS app icon entries, including legacy idiom-only entries."""
    platform = str(entry.get("platform") or "").strip().lower()
    if platform:
        return platform == "ios"
    idiom = str(entry.get("idiom") or "").strip().lower()
    return idiom in {"iphone", "ipad", "ios-marketing"}


def validate_project_and_export(root: Path) -> list[str]:
    problems: list[str] = []
    project_path = root / "project.yml"
    team_id = ""
    if not project_path.is_file():
        problems.append("Missing project.yml")
    else:
        text = project_path.read_text(encoding="utf-8")
        for fragment in REQUIRED_PROJECT_YML_FRAGMENTS:
            if fragment not in text:
                problems.append(f"project.yml missing required release setting: {fragment}")
        team_match = re.search(r"^\s*DEVELOPMENT_TEAM:\s*[\"']?([A-Z0-9]+)[\"']?\s*$", text, re.MULTILINE)
        team_id = team_match.group(1) if team_match else ""
        if not team_id:
            problems.append("project.yml missing DEVELOPMENT_TEAM")
        versions = re.findall(r"^\s*MARKETING_VERSION:\s*[\"']?([0-9.]+)[\"']?\s*$", text, re.MULTILINE)
        if not versions:
            problems.append("project.yml missing MARKETING_VERSION")
        for version in versions:
            if version in SUBMITTED_VERSIONS:
                problems.append(
                    f"project.yml MARKETING_VERSION {version} was already submitted to Apple; use a new version"
                )

    export_plist = root / "Apps/FichaApp/ExportOptions-AppStore.plist"
    if not export_plist.is_file():
        problems.append("Missing Apps/FichaApp/ExportOptions-AppStore.plist")
    else:
        try:
            plist = plistlib.loads(export_plist.read_bytes())
        except Exception as err:  # noqa: BLE001
            problems.append(f"Invalid plist in ExportOptions-AppStore.plist: {err}")
        else:
            if plist.get("method") != "app-store-connect":
                problems.append(
                    f"ExportOptions-AppStore.plist: expected method 'app-store-connect', got {plist.get('method')!r}"
                )
            plist_team = str(plist.get("teamID") or "").strip()
            if not plist_team:
                problems.append("ExportOptions-AppStore.plist: missing teamID")
            elif team_id and plist_team != team_id:
                problems.append(
                    f"ExportOptions-AppStore.plist: teamID {plist_team!r} does not match project.yml DEVELOPMENT_TEAM {team_id!r}"
                )

    return problems


def validate_all(root: Path = ROOT) -> list[str]:
    return (
        validate_asc_submit(root)
        + validate_app_icons(root)
        + validate_project_and_export(root)
    )


def main() -> int:
    problems = validate_all(ROOT)
    if problems:
        for problem in problems:
            print(f"ERROR: {problem}", file=sys.stderr)
        return 1
    print("OK: ASC metadata, AppIcon catalog, project.yml, and ExportOptions-AppStore.plist are valid.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
