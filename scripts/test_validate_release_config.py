"""Unit tests for scripts/validate-release-config.py."""
from __future__ import annotations

import importlib.util
import json
import plistlib
import shutil
import struct
import tempfile
import unittest
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "scripts/validate-release-config.py"

spec = importlib.util.spec_from_file_location("validate_release_config", SCRIPT)
assert spec and spec.loader
validator = importlib.util.module_from_spec(spec)
spec.loader.exec_module(validator)


def make_png(width: int, height: int, color_type: int) -> bytes:
    ihdr = struct.pack(">IIBBBBB", width, height, 8, color_type, 0, 0, 0)
    ihdr_chunk = (
        struct.pack(">I", len(ihdr))
        + b"IHDR"
        + ihdr
        + struct.pack(">I", zlib.crc32(b"IHDR" + ihdr) & 0xFFFFFFFF)
    )
    iend_chunk = struct.pack(">I", 0) + b"IEND" + struct.pack(">I", zlib.crc32(b"IEND") & 0xFFFFFFFF)
    return b"\x89PNG\r\n\x1a\n" + ihdr_chunk + iend_chunk


class ValidateReleaseConfigTests(unittest.TestCase):
    def test_repo_passes_validation(self) -> None:
        self.assertEqual(validator.validate_all(ROOT), [])

    def test_asc_limit_and_bundle_id_mismatch_caught(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / ".github").mkdir()
            (root / "project.yml").write_text("PRODUCT_BUNDLE_IDENTIFIER: com.example.other\n", encoding="utf-8")
            asc = json.loads((ROOT / ".github/asc-submit.json").read_text(encoding="utf-8"))
            asc["metadata"]["subtitle"] = "x" * 31
            (root / ".github/asc-submit.json").write_text(json.dumps(asc), encoding="utf-8")
            problems = validator.validate_asc_submit(root)
            self.assertTrue(any("exceeds ASC limit 30" in p for p in problems), problems)
            self.assertTrue(any("not found in project.yml" in p for p in problems), problems)

    def test_ios_alpha_icon_and_wrong_dimensions_caught(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            iconset = root / "Apps/FichaApp/Assets.xcassets/AppIcon.appiconset"
            iconset.mkdir(parents=True)
            (iconset / "AppIcon-1024.png").write_bytes(make_png(512, 512, color_type=6))
            (iconset / "Orphan.png").write_bytes(make_png(1024, 1024, color_type=2))
            contents = {
                "images": [
                    {"filename": "AppIcon-1024.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}
                ],
                "info": {"author": "xcode", "version": 1},
            }
            (iconset / "Contents.json").write_text(json.dumps(contents), encoding="utf-8")
            problems = validator.validate_app_icons(root)
            self.assertTrue(any("dimensions (512, 512)" in p for p in problems), problems)
            self.assertTrue(any("must be opaque" in p for p in problems), problems)
            self.assertTrue(any("unreferenced PNG file: Orphan.png" in p for p in problems), problems)

    def test_submitted_marketing_version_caught(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            submitted = validator.SUBMITTED_VERSIONS[0]
            (root / "project.yml").write_text(f'    MARKETING_VERSION: "{submitted}"\n', encoding="utf-8")
            problems = validator.validate_project_and_export(root)
            self.assertTrue(any("already submitted to Apple" in p for p in problems), problems)

    def test_missing_project_key_and_bad_export_plist_caught(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "project.yml").write_text("name: Ficha\n", encoding="utf-8")
            export_dir = root / "Apps/FichaApp"
            export_dir.mkdir(parents=True)
            (export_dir / "ExportOptions-AppStore.plist").write_bytes(
                plistlib.dumps({"method": "development"})
            )
            problems = validator.validate_project_and_export(root)
            self.assertTrue(any("INFOPLIST_KEY_ITSAppUsesNonExemptEncryption" in p for p in problems), problems)
            self.assertTrue(any("DEVELOPMENT_TEAM" in p for p in problems), problems)
            self.assertTrue(any("app-store-connect" in p for p in problems), problems)

    def test_export_team_id_mismatch_caught(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            project_text = (ROOT / "project.yml").read_text(encoding="utf-8")
            (root / "project.yml").write_text(project_text, encoding="utf-8")
            export_dir = root / "Apps/FichaApp"
            export_dir.mkdir(parents=True)
            plist = plistlib.loads((ROOT / "Apps/FichaApp/ExportOptions-AppStore.plist").read_bytes())
            plist["teamID"] = "WRONGTEAM9"
            (export_dir / "ExportOptions-AppStore.plist").write_bytes(plistlib.dumps(plist))
            problems = validator.validate_project_and_export(root)
            self.assertTrue(any("does not match project.yml DEVELOPMENT_TEAM" in p for p in problems), problems)

    def test_missing_and_empty_screenshot_directories_caught(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / ".github").mkdir()
            (root / "project.yml").write_text(
                "PRODUCT_BUNDLE_IDENTIFIER: com.example.ficha\n", encoding="utf-8"
            )
            asc = json.loads((ROOT / ".github/asc-submit.json").read_text(encoding="utf-8"))
            (root / ".github/asc-submit.json").write_text(json.dumps(asc), encoding="utf-8")
            shots = root / asc["screenshots_dir"]
            (shots / "iphone-6-9").mkdir(parents=True)
            (shots / "ipad-13").mkdir(parents=True)
            (shots / "ipad-13/01-gallery.png").write_bytes(make_png(10, 10, 2))
            problems = validator.validate_asc_submit(root)
            self.assertTrue(
                any("no PNG files" in p and "iphone-6-9" in p for p in problems), problems
            )
            self.assertFalse(
                any("screenshot" in p and "ipad-13" in p for p in problems), problems
            )

    def test_missing_screenshots_dir_and_slot_dir_caught(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / ".github").mkdir()
            (root / "project.yml").write_text(
                "PRODUCT_BUNDLE_IDENTIFIER: com.example.ficha\n", encoding="utf-8"
            )
            asc = json.loads((ROOT / ".github/asc-submit.json").read_text(encoding="utf-8"))
            (root / ".github/asc-submit.json").write_text(json.dumps(asc), encoding="utf-8")
            problems = validator.validate_asc_submit(root)
            self.assertTrue(any("screenshots_dir not found" in p for p in problems), problems)

            shots = root / asc["screenshots_dir"]
            shots.mkdir(parents=True)
            problems = validator.validate_asc_submit(root)
            self.assertTrue(
                any("missing screenshot directory" in p and "iphone-6-9" in p for p in problems), problems
            )

    def test_screenshot_dir_escape_and_empty_category_caught(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / ".github").mkdir()
            (root / "project.yml").write_text(
                "PRODUCT_BUNDLE_IDENTIFIER: com.example.ficha\n", encoding="utf-8"
            )
            asc = json.loads((ROOT / ".github/asc-submit.json").read_text(encoding="utf-8"))
            asc["screenshots_dir"] = "../outside"
            asc["platforms"]["ios"]["screenshots"]["iphone-6-9"] = ""
            (root / ".github/asc-submit.json").write_text(json.dumps(asc), encoding="utf-8")
            problems = validator.validate_asc_submit(root)
            self.assertTrue(any("escapes repository root" in p for p in problems), problems)
            self.assertTrue(any("has no ASC category" in p for p in problems), problems)

    def test_duplicate_icon_and_legacy_idiom_alpha_caught(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            iconset = root / "Apps/FichaApp/Assets.xcassets/AppIcon.appiconset"
            iconset.mkdir(parents=True)
            (iconset / "icon.png").write_bytes(make_png(1024, 1024, color_type=6))
            contents = {
                "images": [
                    {"filename": "icon.png", "idiom": "iphone", "size": "1024x1024", "scale": "1x"},
                    {"filename": "icon.png", "idiom": "ipad", "size": "1024x1024", "scale": "1x"},
                ],
                "info": {"author": "xcode", "version": 1},
            }
            (iconset / "Contents.json").write_text(json.dumps(contents), encoding="utf-8")
            problems = validator.validate_app_icons(root)
            self.assertTrue(any("duplicate reference: icon.png" in p for p in problems), problems)
            self.assertTrue(any("must be opaque" in p for p in problems), problems)


if __name__ == "__main__":
    unittest.main()
