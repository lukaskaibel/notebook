import SwiftUI
import XCTest
@testable import NotebookKit

final class OutlineTextDirectionTests: XCTestCase {
    func testFirstStrongDirectionAndNeutralFallback() {
        XCTAssertEqual(OutlineTextDirection.direction(of: "123 — مرحبا", fallback: .leftToRight), .rightToLeft)
        XCTAssertEqual(OutlineTextDirection.direction(of: "123 — שלום", fallback: .leftToRight), .rightToLeft)
        XCTAssertEqual(OutlineTextDirection.direction(of: "English مرحبا", fallback: .rightToLeft), .leftToRight)
        XCTAssertEqual(OutlineTextDirection.direction(of: "123 — 👋", fallback: .rightToLeft), .rightToLeft)
        XCTAssertEqual(OutlineTextDirection.direction(of: "123 — 👋", fallback: .leftToRight), .leftToRight)
    }
}
