import XCTest
@testable import FichaCore

final class FichaURLPolicyExtendedTests: XCTestCase {
    func testAllowedLinkURLs() throws {
        XCTAssertTrue(FichaURLPolicy.isAllowedLinkURL(try XCTUnwrap(URL(string: "https://example.com/path"))))
        XCTAssertTrue(FichaURLPolicy.isAllowedLinkURL(try XCTUnwrap(URL(string: "myapp://widget/open"))))

        for scheme in ["javascript", "data", "file", "blob", "vbscript", "about"] {
            let url = try XCTUnwrap(URL(string: "\(scheme):alert(1)"))
            XCTAssertFalse(FichaURLPolicy.isAllowedLinkURL(url), "Expected \(scheme) to be blocked")
        }
        XCTAssertFalse(FichaURLPolicy.isAllowedLinkURL(try XCTUnwrap(URL(string: "/relative/path"))))
    }

    func testAllowedRemoteURLsRejectHTTPAndCredentials() throws {
        XCTAssertNotNil(FichaURLPolicy.remoteURL(from: "  https://api.github.com/zen  "))
        XCTAssertNil(FichaURLPolicy.remoteURL(from: "http://api.github.com/zen"))
        XCTAssertNil(FichaURLPolicy.remoteURL(from: "https://user:pass@api.github.com/zen"))
        XCTAssertNil(FichaURLPolicy.remoteURL(from: "https://"))
    }

    func testRemoteURLRejectsPrivateAndLocalHosts() {
        let blocked = [
            "https://localhost/api",
            "https://sub.localhost/api",
            "https://printer.local/status",
            "https://metadata.internal/latest",
            "https://127.0.0.1/api",
            "https://10.0.0.5/api",
            "https://172.16.0.1/api",
            "https://172.31.255.254/api",
            "https://192.168.1.1/api",
            "https://169.254.169.254/latest/meta-data",
            "https://100.64.0.1/api",
            "https://0.0.0.0/api",
            "https://224.0.0.1/api",
            "https://[::1]/api",
            "https://[::1%25lo0]/api",
            "https://[0:0:0:0:0:0:0:1]/api",
            "https://[0000:0000:0000:0000:0000:0000:0000:0000]/api",
            "https://[ff02::1]/api",
            "https://[fe80::1]/api",
            "https://[fc00::1]/api",
            "https://[fd12:3456::1]/api",
            "https://[::ffff:127.0.0.1]/api",
            "https://[0:0:0:0:0:ffff:127.0.0.1]/api"
        ]
        for raw in blocked {
            XCTAssertNil(FichaURLPolicy.remoteURL(from: raw), "Expected SSRF/private URL to be blocked: \(raw)")
        }

        XCTAssertNotNil(FichaURLPolicy.remoteURL(from: "https://172.32.0.1/public"))
        XCTAssertNotNil(FichaURLPolicy.remoteURL(from: "https://1.1.1.1/dns-query"))
        XCTAssertNotNil(FichaURLPolicy.remoteURL(from: "https://[2001:4860:4860::8888]/dns-query"))
    }
}
