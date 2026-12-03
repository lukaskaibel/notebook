import Foundation
import SwiftUI

/// Outline labels follow the first strong direction of their text, not the surrounding interface.
enum OutlineTextDirection {
    private static let firstStrong = try? NSRegularExpression(pattern: #"([\p{bc=R}\p{bc=AL}])|\p{bc=L}"#)

    static func direction(of text: String, fallback: LayoutDirection) -> LayoutDirection {
        guard let match = firstStrong?.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) else {
            return fallback
        }
        return match.range(at: 1).location == NSNotFound ? .leftToRight : .rightToLeft
    }
}
