#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// What the layout manager asks the editor while it lays out and draws.
@MainActor
protocol EditorLayoutSource: AnyObject {
    /// Whether hidden punctuation at this character is shown, because the caret is next to it.
    func isRevealed(_ characterIndex: Int) -> Bool
    var isDarkAppearance: Bool { get }
    /// Something drawn later than it was laid out (a picture finished decoding): draw it again.
    func objectNeedsDisplay(_ range: NSRange)
    /// Something changed size (a diagram finished drawing): lay it out again.
    func objectNeedsLayout(_ range: NSRange)
    func noteText(for url: URL) -> String?
    /// Quick Look without the note's folder: nothing next to the note is read, and it shows by its name.
    var isFolderOutOfReach: Bool { get }
    /// A drawing is open in a canvas over the text, which draws it.
    func showsCanvas(for picture: URL) -> Bool
    /// What is drawn over the table that starts here while it is typed in or the pointer is over it.
    func tableOverlay(for location: Int) -> TableModel.Overlay
}

extension EditorLayoutSource {
    func tableOverlay(for location: Int) -> TableModel.Overlay { TableModel.Overlay() }
}

/// TextKit 1 layout with Notebook's live preview: hidden Markdown punctuation gets no glyph at all, objects (checkboxes,
/// pictures, tables) are laid out as an empty box of their size in place of their first character and drawn into it.
/// Because nothing is inserted or removed, every character keeps its place and the caret never jumps.
@MainActor
final class NotebookLayoutManager: NSLayoutManager, @preconcurrency NSLayoutManagerDelegate {
    weak var source: EditorLayoutSource?
    /// The ranges the text view has selected, for drawing selected objects.
    var selectedRanges: [NSRange] = []
    /// For a copy that is printed or exported: controls for editing (a link's pencil) take no room and aren't drawn.
    var hidesEditingControls = false
    /// For Quick Look, which may read the note but not the pictures next to it: a picture it can't read is out of
    /// reach rather than missing, and shows by its name.
    var picturesOutOfReach = false
    /// Quick Look without the note's folder (`EditorLayoutSource.isFolderOutOfReach`): the pictures, files and notes the
    /// note shows are drawn by their names and kinds, without reading them.
    private var filesOutOfReach: Bool { source?.isFolderOutOfReach ?? false }
    /// Where the code block with the copy button over it starts: its language label makes way for the button.
    var copyButtonBlock: Int?
    /// Show Changes in Version History: what was added since an earlier version and what was taken out, marked in it.
    var changeMarks: [VersionChanges.Mark] = []

    override init() {
        super.init()
        delegate = self
        allowsNonContiguousLayout = false
        usesFontLeading = false
    }

    required init?(coder: NSCoder) { fatalError() }

    private func showsAsObject(_ object: EditorObject, _ index: Int) -> Bool {
        !object.revealable || !(source?.isRevealed(index) ?? false)
    }

    func object(at index: Int) -> EditorObject? {
        guard let storage = textStorage, index >= 0, index < storage.length else { return nil }
        return storage.attribute(.notebookObject, at: index, effectiveRange: nil) as? EditorObject
    }

    /// A line break laid out as a space, which keeps the paragraph going (AsciiDoc's).
    func isSoftBreak(_ index: Int) -> Bool {
        guard let storage = textStorage, index >= 0, index < storage.length else { return false }
        return storage.attribute(.notebookSoftBreak, at: index, effectiveRange: nil) != nil
    }

    func isHidden(_ index: Int) -> Bool {
        guard let storage = textStorage, index >= 0, index < storage.length,
              let mode = storage.attribute(.notebookHidden, at: index, effectiveRange: nil) as? Int else { return false }
        return mode == HiddenMode.always.rawValue || !(source?.isRevealed(index) ?? false)
    }

    // MARK: - Glyphs

    func layoutManager(
        _ layoutManager: NSLayoutManager,
        shouldGenerateGlyphs glyphs: UnsafePointer<CGGlyph>,
        properties props: UnsafePointer<NSLayoutManager.GlyphProperty>,
        characterIndexes charIndexes: UnsafePointer<Int>,
        font aFont: NSFont,
        forGlyphRange glyphRange: NSRange
    ) -> Int {
        guard let storage = textStorage else { return 0 }
        let count = glyphRange.length
        let length = storage.length
        var changed: [NSLayoutManager.GlyphProperty]?
        // The two attributes are read a run at a time: reading all of a character's attributes, a dictionary to bridge
        // for every one, was most of the time glyphs took.
        var object: EditorObject?
        var objectRun = NSRange(location: 0, length: 0)
        var mode: Int?
        var modeRun = NSRange(location: 0, length: 0)
        for i in 0..<count {
            let index = charIndexes[i]
            guard index < length else { continue }
            if !NSLocationInRange(index, objectRun) {
                object = storage.attribute(.notebookObject, at: index, effectiveRange: &objectRun) as? EditorObject
            }
            if !NSLocationInRange(index, modeRun) {
                mode = storage.attribute(.notebookHidden, at: index, effectiveRange: &modeRun) as? Int
            }
            if let object, showsAsObject(object, index) {
                if changed == nil { changed = Array(UnsafeBufferPointer(start: props, count: count)) }
                changed![i] = .controlCharacter
            } else if let mode, mode == HiddenMode.always.rawValue || !(source?.isRevealed(index) ?? false) {
                // A control glyph without width rather than a null glyph: null glyphs at the start of a paragraph
                // make TextKit lay its first line out as a continuation line.
                if changed == nil { changed = Array(UnsafeBufferPointer(start: props, count: count)) }
                changed![i] = .controlCharacter
            }
        }
        guard let changed else { return 0 }
        changed.withUnsafeBufferPointer { buffer in
            layoutManager.setGlyphs(glyphs, properties: buffer.baseAddress!, characterIndexes: charIndexes, font: aFont, forGlyphRange: glyphRange)
        }
        return count
    }

    func layoutManager(_ layoutManager: NSLayoutManager, shouldUse action: NSLayoutManager.ControlCharacterAction, forControlCharacterAt charIndex: Int) -> NSLayoutManager.ControlCharacterAction {
        if isSoftBreak(charIndex) { return .whitespace }
        if let object = object(at: charIndex), showsAsObject(object, charIndex) { return .whitespace }
        if isHidden(charIndex) { return .zeroAdvancement }
        return action
    }

    /// Lines that hold a picture, table or diagram are as tall as it is, worked out when the line is laid out so
    /// the size follows the width of the window.
    func layoutManager(
        _ layoutManager: NSLayoutManager,
        shouldSetLineFragmentRect lineFragmentRect: UnsafeMutablePointer<NSRect>,
        lineFragmentUsedRect: UnsafeMutablePointer<NSRect>,
        baselineOffset: UnsafeMutablePointer<CGFloat>,
        in textContainer: NSTextContainer,
        forGlyphRange glyphRange: NSRange
    ) -> Bool {
        guard let (index, object) = blockObject(inGlyphRange: glyphRange) else { return false }
        let style = textStorage?.attribute(.paragraphStyle, at: index, effectiveRange: nil) as? NSParagraphStyle
        let before = style?.paragraphSpacingBefore ?? 0
        let after = style?.paragraphSpacing ?? 0
        let size = blockSize(object, at: index, width: lineFragmentRect.pointee.width - (style?.firstLineHeadIndent ?? 0))
        lineFragmentRect.pointee.size.height = before + size.height + after
        lineFragmentUsedRect.pointee.size.height = before + size.height
        lineFragmentUsedRect.pointee.size.width = max(lineFragmentUsedRect.pointee.width, size.width)
        baselineOffset.pointee = before + size.height
        return true
    }

    /// The picture, table or diagram that makes up a line, if it holds one.
    func blockObject(inGlyphRange glyphRange: NSRange) -> (Int, EditorObject)? {
        guard let storage = textStorage else { return nil }
        let characters = characterRange(forGlyphRange: glyphRange, actualGlyphRange: nil)
        var found: (Int, EditorObject)?
        storage.enumerateAttribute(.notebookObject, in: characters) { value, range, stop in
            if let object = value as? EditorObject, object.isBlock, showsAsObject(object, range.location) {
                found = (range.location, object)
                stop.pointee = true
            }
        }
        return found
    }

    /// The size a block object is drawn at in a line this wide.
    func blockSize(_ object: EditorObject, at index: Int, width: CGFloat) -> CGSize {
        box(for: object, at: index, width: max(40, width - 2), font: EditorStyle.body).size
    }

    func layoutManager(
        _ layoutManager: NSLayoutManager,
        boundingBoxForControlGlyphAt glyphIndex: Int,
        for textContainer: NSTextContainer,
        proposedLineFragment proposedRect: NSRect,
        glyphPosition: NSPoint,
        characterIndex charIndex: Int
    ) -> NSRect {
        if isSoftBreak(charIndex) {
            // A table's line breaks while it is typed in join its lines without room.
            if textStorage?.attribute(.notebookSoftBreak, at: charIndex, effectiveRange: nil) as? Bool == false { return .zero }
            let font = (textStorage?.attribute(.font, at: charIndex, effectiveRange: nil) as? NSFont) ?? EditorStyle.body
            return NSRect(x: 0, y: 0, width: ceil((" " as NSString).size(withAttributes: [.font: font]).width), height: 0)
        }
        guard let object = object(at: charIndex) else { return .zero }
        let font = (textStorage?.attribute(.font, at: charIndex, effectiveRange: nil) as? NSFont) ?? EditorStyle.body
        if object.isBlock {
            // The line is made as tall as the object in shouldSetLineFragmentRect; here it only takes the width.
            let size = blockSize(object, at: charIndex, width: proposedRect.width)
            return NSRect(x: 0, y: 0, width: size.width, height: 1)
        }
        let available = max(40, proposedRect.width - glyphPosition.x - 2)
        return box(for: object, at: charIndex, width: available, font: font)
    }

    /// The room an object takes, relative to the baseline of its line.
    private func box(for object: EditorObject, at index: Int, width: CGFloat, font: NSFont) -> NSRect {
        let objectRange = object.range(at: index)
        switch object.kind {
        case .bullet:
            return NSRect(x: 0, y: 0, width: EditorStyle.listIndent, height: 4)
        case .checkbox:
            return NSRect(x: 0, y: 0, width: EditorStyle.checkboxWidth, height: 4)
        case .quoteBar:
            return NSRect(x: 0, y: 0, width: EditorStyle.quoteIndent, height: 4)
        case .chipLead:
            return NSRect(x: 0, y: 0, width: font.pointSize + 6, height: 4)
        case .chipTrail:
            return NSRect(x: 0, y: 0, width: 6, height: 4)
        case .image(let url, _, let inline):
            let size = filesOutOfReach ? nil : url.flatMap { ImageStore.shared.size(of: $0) }
            if inline {
                guard let size else { return NSRect(x: 0, y: font.descender, width: font.pointSize * 1.4, height: font.pointSize * 1.4) }
                let height = min(size.height, font.pointSize * 1.4)
                return NSRect(x: 0, y: font.descender, width: size.width * height / size.height, height: height)
            }
            guard let size else { return NSRect(x: 0, y: 0, width: min(width, 420), height: 64) }
            var display = size
            if display.width > width { display = CGSize(width: width, height: size.height * width / size.width) }
            if display.height > 560 { display = CGSize(width: display.width * 560 / display.height, height: 560) }
            return NSRect(x: 0, y: 0, width: floor(display.width), height: floor(display.height))
        case .drawing(let url):
            // As wide as the text, wherever it was drawn; as tall as that makes it.
            let known = filesOutOfReach ? nil : DrawingStore.shared.size(of: url) ?? ImageStore.shared.size(of: url)
            if known == nil, picturesOutOfReach { return NSRect(x: 0, y: 0, width: min(width, 420), height: 64) }
            let size = known ?? CGSize(width: width, height: width / 2)
            return NSRect(x: 0, y: 0, width: floor(width), height: max(24, (size.height * floor(width) / max(1, size.width)).rounded()))
        case .fileCard:
            return NSRect(x: 0, y: 0, width: min(width, 440), height: 68)
        case .noteEmbed:
            return NSRect(x: 0, y: 0, width: width, height: 116)
        case .horizontalRule:
            return NSRect(x: 0, y: 0, width: width, height: 4)
        case .table(let model):
            let size = model.layout(maxWidth: width).size
            return NSRect(x: 0, y: 0, width: min(width, size.width + 1), height: size.height + 1)
        case .mermaid(let source):
            switch DiagramStore.diagram(source, isDark: self.source?.isDarkAppearance ?? false, ready: { [weak self] in self?.source?.objectNeedsLayout(objectRange) }) {
            case .some(.some(let image)):
                var size = image.size
                if size.width > width { size = CGSize(width: width, height: size.height * width / size.width) }
                return NSRect(x: 0, y: 0, width: width, height: ceil(size.height) + 16)
            case .some(.none):
                return NSRect(x: 0, y: 0, width: width, height: 64)
            case .none:
                return NSRect(x: 0, y: 0, width: width, height: 120)
            }
        case .mathBlock(let tex):
            guard let math = MathStore.render(tex, display: true, size: EditorStyle.displayMathSize, color: Theme.text.resolved(dark: source?.isDarkAppearance ?? false)) else {
                return NSRect(x: 0, y: 0, width: width, height: 44)
            }
            return NSRect(x: 0, y: 0, width: width, height: ceil(math.image.size.height) + 20)
        case .mathInline(let tex):
            guard let math = MathStore.render(tex, display: false, size: font.pointSize * 1.08, color: Theme.text.resolved(dark: source?.isDarkAppearance ?? false)) else {
                return NSRect(x: 0, y: 0, width: font.pointSize, height: font.pointSize)
            }
            return NSRect(x: 0, y: -math.descent, width: ceil(math.image.size.width) + 2, height: ceil(math.ascent + math.descent))
        case .callout(let type, let label) where object.fillsLine:
            _ = (type, label)
            return NSRect(x: 0, y: 0, width: width, height: 4)
        case .callout(let type, let label):
            var width: CGFloat = 24
            if let label {
                width += ceil((label as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: EditorStyle.bodySize, weight: .semibold)]).width) + 4
            }
            _ = type
            return NSRect(x: 0, y: 0, width: width, height: 4)
        case .linkEdit:
            return NSRect(x: 0, y: 0, width: hidesEditingControls ? 0 : ceil(font.pointSize * 0.85) + 3, height: 4)
        case .todoPill(let pill):
            return NSRect(x: 0, y: 0, width: pill.width(after: bodyFont(at: index)), height: 4)
        case .replacement(let shown):
            let face = bodyFont(at: index)
            if let shape = SignShape.shape(shown, font: face) { return NSRect(x: 0, y: 0, width: ceil(shape.advance), height: 4) }
            return NSRect(x: 0, y: 0, width: ceil((shown as NSString).size(withAttributes: [.font: face]).width), height: 4)
        case .listNumber(let label):
            // With the space after it, which is hidden with the rest of the marker.
            return NSRect(x: 0, y: 0, width: MarkdownStyler.numberWidth(label + " "), height: 4)
        case .frontmatter(let count, let attributes):
            let text = frontmatterLabel(count, attributes: attributes) as NSString
            let textWidth = ceil(text.size(withAttributes: [.font: NSFont.systemFont(ofSize: 12, weight: .medium)]).width)
            return NSRect(x: 0, y: 0, width: textWidth + 40, height: 26)
        }
    }

    /// The text's own font at an index: an emoji's character has the emoji font the system put there for it.
    private func bodyFont(at index: Int) -> NSFont {
        guard let font = textStorage?.attribute(.font, at: index, effectiveRange: nil) as? NSFont else { return EditorStyle.body }
        return font.familyName == "Apple Color Emoji" || font.fontName.contains("Emoji") ? EditorStyle.face(font.pointSize, weight: .regular) : font
    }

    func frontmatterLabel(_ count: Int, attributes: Bool) -> String {
        if attributes { return count == 1 ? "1 attribute" : "\(count) attributes" }
        return count == 1 ? "1 property" : "\(count) properties"
    }

    // MARK: - Geometry

    /// Where an object's box is, in the text view's coordinates.
    func rect(forObjectAt index: Int, origin: NSPoint) -> NSRect? {
        guard let container = textContainers.first, index < (textStorage?.length ?? 0) else { return nil }
        let glyph = glyphIndexForCharacter(at: index)
        guard glyph < numberOfGlyphs, propertyForGlyph(at: glyph).contains(.controlCharacter), let object = object(at: index), showsAsObject(object, index) else { return nil }
        return boundingRect(forGlyphRange: NSRange(location: glyph, length: 1), in: container).offsetBy(dx: origin.x, dy: origin.y)
    }

    /// Where a picture, table or drawing on a line of its own is drawn, in the text view's coordinates: the whole
    /// box, which the glyph's own rectangle isn't.
    func blockObjectRect(at index: Int, origin: NSPoint) -> NSRect? {
        guard let object = object(at: index), object.isBlock, index < (textStorage?.length ?? 0) else { return nil }
        let glyph = glyphIndexForCharacter(at: index)
        guard glyph < numberOfGlyphs, propertyForGlyph(at: glyph).contains(.controlCharacter) else { return nil }
        let line = lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil)
        let style = textStorage?.attribute(.paragraphStyle, at: index, effectiveRange: nil) as? NSParagraphStyle
        let size = blockSize(object, at: index, width: line.width - (style?.firstLineHeadIndent ?? 0))
        return NSRect(x: line.minX + (style?.firstLineHeadIndent ?? 0) + origin.x, y: line.minY + origin.y + (style?.paragraphSpacingBefore ?? 0),
                      width: size.width, height: size.height)
    }

    /// The baseline of the line a glyph is on, as drawn. The glyph's location is already raised by the line's baseline
    /// offset: taking it off again put checkboxes and bullets two points above the middle of their text.
    func baseline(forGlyphAt glyph: Int, origin: NSPoint) -> CGFloat {
        let line = lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil)
        return origin.y + line.minY + location(forGlyphAt: glyph).y
    }

    private func isSelected(_ range: NSRange) -> Bool {
        selectedRanges.contains { $0.length > 0 && NSIntersectionRange($0, range).length == range.length }
    }

    // MARK: - Drawing

    override func drawBackground(forGlyphRange glyphsToShow: NSRange, at origin: NSPoint) {
        if let storage = textStorage, let container = textContainers.first {
            let characters = characterRange(forGlyphRange: glyphsToShow, actualGlyphRange: nil)
            var drawn = Set<ObjectIdentifier>()
            // Blocks first, the boxes of the text in them on top.
            for key in [NSAttributedString.Key.notebookBlockDecoration, .notebookDecoration] {
                storage.enumerateAttribute(key, in: characters) { value, run, _ in
                    guard let decoration = value as? Decoration, !drawn.contains(ObjectIdentifier(decoration)) else { return }
                    drawn.insert(ObjectIdentifier(decoration))
                    drawDecoration(decoration, range: extent(of: decoration, around: run, key: key), container: container, origin: origin)
                }
            }
            #if os(iOS)
            // On the Mac the text view draws them, as they reach into the margin it keeps the text from.
            if !changeMarks.isEmpty { drawChangeMarks(in: characters, container: container, origin: origin) }
            #endif
        }
        super.drawBackground(forGlyphRange: glyphsToShow, at: origin)
    }

    /// Lines added since the version on green, lines taken out on red, as in a diff, and within a line that changed the
    /// words that did, stronger, those taken out struck through. A + or − in the margin says it without the colour.
    func drawChangeMarks(in characters: NSRange, container: NSTextContainer, origin: NSPoint) {
        guard let length = textStorage?.length else { return }
        let isDark = source?.isDarkAppearance == true
        let shown = NSRange(location: characters.location, length: characters.length + 1)
        for mark in changeMarks where mark.range.upperBound <= length && NSIntersectionRange(mark.range, shown).length > 0 {
            let color: NSColor = mark.kind == .added ? .systemGreen : .systemRed
            if mark.isLine {
                guard let line = blockRect(mark.range, container: container, origin: origin) else { continue }
                // Into the margin where there is one; an iPhone has little, and the sign needs it more.
                let box = line.insetBy(dx: -min(6, max(0, line.minX - 14)), dy: -1)
                color.withAlphaComponent(isDark ? 0.17 : 0.11).setFill()
                NSBezierPath(roundedRect: box, xRadius: 5, yRadius: 5).fill()
                let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .semibold)
                let sign = NSAttributedString(string: mark.kind == .added ? "+" : "−", attributes: [.font: font, .foregroundColor: color])
                let glyph = glyphIndexForCharacter(at: mark.range.location)
                let baseline = glyph < numberOfGlyphs ? self.baseline(forGlyphAt: glyph, origin: origin) : box.minY + font.ascender
                sign.draw(at: CGPoint(x: max(2, box.minX - 16), y: baseline - font.ascender))
            } else {
                enumerateRects(mark.range, container: container) { rect in
                    let box = NSRect(x: rect.minX - 1.5, y: rect.minY, width: rect.width + 3, height: rect.height).offsetBy(dx: origin.x, dy: origin.y)
                    color.withAlphaComponent(isDark ? 0.36 : 0.24).setFill()
                    NSBezierPath(roundedRect: box, xRadius: 3, yRadius: 3).fill()
                    guard mark.kind == .removed else { return }
                    color.withAlphaComponent(0.8).setFill()
                    NSRect(x: box.minX, y: box.midY - 0.5, width: box.width, height: 1).fill()
                }
            }
        }
    }

    /// Where a heading's level shows while the caret is on it: in the margin, left of the text.
    func headingMarkRect(at index: Int, origin: NSPoint) -> NSRect? {
        guard let storage = textStorage, index < storage.length else { return nil }
        let glyph = glyphIndexForCharacter(at: index)
        guard glyph < numberOfGlyphs else { return nil }
        let line = lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil)
        let font = (storage.attribute(.font, at: index, effectiveRange: nil) as? NSFont) ?? EditorStyle.body
        let center = baseline(forGlyphAt: glyph, origin: origin) - font.capHeight / 2
        return NSRect(x: origin.x + line.minX - 34, y: center - 9, width: 24, height: 18)
    }

    func drawHeadingMark(_ level: Int, in rect: NSRect) {
        Theme.control.setFill()
        NSBezierPath(roundedRect: rect, xRadius: 5, yRadius: 5).fill()
        let label = NSAttributedString(string: "H\(level)", attributes: [.font: NSFont.systemFont(ofSize: 10.5, weight: .bold), .foregroundColor: Theme.textTertiary])
        let size = label.size()
        label.draw(at: CGPoint(x: rect.midX - size.width / 2, y: rect.midY - size.height / 2))
    }

    /// Selected pictures, tables and diagrams draw their own selection, so the text selection behind them is left out.
    override func fillBackgroundRectArray(_ rectArray: UnsafePointer<NSRect>, count rectCount: Int, forCharacterRange charRange: NSRange, color: NSColor) {
        if let storage = textStorage, charRange.length > 0, charRange.upperBound <= storage.length {
            var covered = true
            var index = charRange.location
            while index < charRange.upperBound {
                if let object = object(at: index), object.isBlock, showsAsObject(object, index) {
                    index = max(index + 1, object.range(at: index).upperBound)
                } else if let mode = storage.attribute(.notebookHidden, at: index, effectiveRange: nil) as? Int, mode == HiddenMode.always.rawValue {
                    index += 1
                } else if (storage.string as NSString).character(at: index) == 10 {
                    index += 1
                } else {
                    covered = false
                    break
                }
            }
            if covered { return }
        }
        super.fillBackgroundRectArray(rectArray, count: rectCount, forCharacterRange: charRange, color: color)
    }

    /// Marks folding in or out (`MarkdownRevealAnimator`) are drawn as see-through as they are far from showing.
    override func showCGGlyphs(_ glyphs: UnsafePointer<CGGlyph>, positions: UnsafePointer<CGPoint>, count: Int, font: NSFont, textMatrix: CGAffineTransform, attributes: [NSAttributedString.Key: Any] = [:], in context: CGContext) {
        guard let fade = attributes[.notebookFade] as? CGFloat else {
            return super.showCGGlyphs(glyphs, positions: positions, count: count, font: font, textMatrix: textMatrix, attributes: attributes, in: context)
        }
        context.saveGState()
        context.setAlpha(fade)
        super.showCGGlyphs(glyphs, positions: positions, count: count, font: font, textMatrix: textMatrix, attributes: attributes, in: context)
        context.restoreGState()
    }

    override func drawGlyphs(forGlyphRange glyphsToShow: NSRange, at origin: NSPoint) {
        super.drawGlyphs(forGlyphRange: glyphsToShow, at: origin)
        guard let storage = textStorage, let container = textContainers.first else { return }
        let characters = characterRange(forGlyphRange: glyphsToShow, actualGlyphRange: nil)
        storage.enumerateAttribute(.notebookObject, in: characters) { value, range, _ in
            guard let object = value as? EditorObject else { return }
            for index in range.location..<range.upperBound {
                guard showsAsObject(object, index) else { continue }
                let glyph = glyphIndexForCharacter(at: index)
                guard glyph < numberOfGlyphs, propertyForGlyph(at: glyph).contains(.controlCharacter) else { continue }
                var rect = boundingRect(forGlyphRange: NSRange(location: glyph, length: 1), in: container).offsetBy(dx: origin.x, dy: origin.y)
                let line = lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil).offsetBy(dx: origin.x, dy: origin.y)
                if object.isBlock {
                    let style = storage.attribute(.paragraphStyle, at: index, effectiveRange: nil) as? NSParagraphStyle
                    let indent = style?.firstLineHeadIndent ?? 0
                    let size = blockSize(object, at: index, width: line.width - indent)
                    rect = NSRect(x: line.minX + indent, y: line.minY + (style?.paragraphSpacingBefore ?? 0), width: size.width, height: size.height)
                }
                let font = (storage.attribute(.font, at: index, effectiveRange: nil) as? NSFont) ?? EditorStyle.body
                draw(object, range: object.range(at: index), in: rect, line: line, baseline: baseline(forGlyphAt: glyph, origin: origin), font: font)
            }
        }
    }

    private func draw(_ object: EditorObject, range objectRange: NSRange, in rect: NSRect, line: NSRect, baseline: CGFloat, font: NSFont) {
        switch object.kind {
        case .bullet(let level):
            let size: CGFloat = 5.5
            let center = CGPoint(x: rect.minX + 9, y: baseline - font.xHeight / 2 - 0.5)
            let dot = NSRect(x: center.x - size / 2, y: center.y - size / 2, width: size, height: size)
            Theme.textTertiary.set()
            switch level % 3 {
            case 0: NSBezierPath(ovalIn: dot).fill()
            case 1:
                let ring = NSBezierPath(ovalIn: dot.insetBy(dx: 0.6, dy: 0.6))
                ring.lineWidth = 1.2
                ring.stroke()
            default: NSBezierPath(rect: dot.insetBy(dx: 0.5, dy: 0.5)).fill()
            }

        case .checkbox(let mark):
            // A circle, as in Notes and Reminders.
            let side = EditorStyle.checkboxSide
            let box = NSRect(x: rect.minX + 1, y: baseline - font.capHeight / 2 - side / 2, width: side, height: side)
            drawCheckbox(mark, in: box)

        case .quoteBar:
            Theme.cardBorder.blended(withFraction: 0.35, of: Theme.textTertiary)?.setFill()
            NSBezierPath(roundedRect: NSRect(x: rect.minX + 2, y: line.minY, width: 3, height: line.height), xRadius: 1.5, yRadius: 1.5).fill()

        case .chipLead(let icon):
            let symbol: String = switch icon {
            case .note: "doc.text"
            case .file: "doc"
            case .missing: "plus"
            case .embed: "rectangle.on.rectangle"
            }
            drawSymbol(symbol, size: font.pointSize * 0.82, color: icon == .missing ? Theme.textTertiary : Theme.accent,
                       center: CGPoint(x: rect.minX + 4 + font.pointSize * 0.45, y: baseline - font.capHeight / 2))

        case .chipTrail:
            break

        case .image(let url, let source, let inline):
            drawImage(url: url, source: source, range: objectRange, in: rect, radius: inline ? 3 : 8)

        case .drawing(let url):
            if filesOutOfReach || picturesOutOfReach && DrawingStore.shared.size(of: url) == nil && ImageStore.shared.size(of: url) == nil {
                drawPlaceholder(url.lastPathComponent, symbol: "pencil.tip.crop.circle", in: rect)
                break
            }
            guard source?.showsCanvas(for: url) != true,
                  let image = DrawingStore.shared.image(for: url, width: rect.width, dark: source?.isDarkAppearance ?? false, ready: { [weak self] in self?.source?.objectNeedsDisplay(objectRange) })
            else { break }
            image.drawUpright(in: rect)

        case .fileCard(let url, let name):
            drawFileCard(url: url, name: name, range: objectRange, in: rect)

        case .noteEmbed(let target, let url):
            drawNoteEmbed(target: target, url: url, in: rect)

        case .horizontalRule:
            Theme.cardBorder.setFill()
            NSRect(x: line.minX, y: floor(baseline - font.xHeight / 2), width: line.width - 2, height: 1).fill()

        case .table(let model):
            var overlay = hidesEditingControls ? TableModel.Overlay() : source?.tableOverlay(for: objectRange.location) ?? TableModel.Overlay()
            // Half of it is in the margin, where the text system doesn't draw again: the text view has it.
            overlay.drawsRowHandle = false
            model.draw(in: NSRect(x: rect.minX, y: rect.minY, width: rect.width - 1, height: rect.height), overlay: overlay)

        case .mermaid(let source):
            switch DiagramStore.diagram(source, isDark: self.source?.isDarkAppearance ?? false, ready: { [weak self] in self?.source?.objectNeedsLayout(objectRange) }) {
            case .some(.some(let image)):
                var size = image.size
                if size.width > rect.width { size = CGSize(width: rect.width, height: size.height * rect.width / size.width) }
                image.drawUpright(in: NSRect(x: rect.minX, y: rect.minY + 8, width: size.width, height: size.height))
            case .some(.none):
                drawPlaceholder("Mermaid diagram couldn't be drawn. Click to edit it.", symbol: "exclamationmark.triangle", in: rect)
            case .none:
                drawPlaceholder("Drawing diagram…", symbol: "point.3.connected.trianglepath.dotted", in: rect)
            }

        case .mathBlock(let tex):
            if let math = MathStore.render(tex, display: true, size: EditorStyle.displayMathSize, color: Theme.text.resolved(dark: source?.isDarkAppearance ?? false)) {
                let size = math.image.size
                let x = rect.minX + max(0, (rect.width - size.width) / 2)
                math.image.drawUpright(in: NSRect(x: x, y: rect.minY + 10, width: size.width, height: size.height))
            } else {
                drawPlaceholder("This formula couldn't be read. Click to edit it.", symbol: "function", in: rect)
            }

        case .mathInline(let tex):
            if let math = MathStore.render(tex, display: false, size: font.pointSize * 1.08, color: Theme.text.resolved(dark: source?.isDarkAppearance ?? false)) {
                let size = math.image.size
                math.image.drawUpright(in: NSRect(x: rect.minX + 1, y: baseline - math.ascent, width: size.width, height: size.height))
            }

        case .callout(let type, let label):
            let color = CalloutStyle.color(type)
            drawSymbol(CalloutStyle.symbol(type), size: 14, color: color, center: CGPoint(x: rect.minX + 9, y: baseline - font.capHeight / 2), weight: .semibold)
            if let label {
                let text = NSAttributedString(string: label, attributes: [.font: NSFont.systemFont(ofSize: EditorStyle.bodySize, weight: .semibold), .foregroundColor: color])
                text.draw(at: CGPoint(x: rect.minX + 24, y: baseline - NSFont.systemFont(ofSize: EditorStyle.bodySize).ascender))
            }

        case .todoPill(let pill):
            drawTodoPill(pill, in: rect, baseline: baseline, body: bodyFont(at: objectRange.location))

        case .linkEdit:
            guard !hidesEditingControls else { break }
            drawSymbol("pencil.line", size: font.pointSize * 0.72, color: Theme.accent.withAlphaComponent(0.75),
                       center: CGPoint(x: rect.midX + 0.5, y: baseline - font.capHeight / 2 + 0.5))

        case .replacement(let shown):
            let color = (textStorage?.attribute(.foregroundColor, at: objectRange.location, effectiveRange: nil) as? NSColor) ?? Theme.textBody
            let face = bodyFont(at: objectRange.location)
            if let shape = SignShape.shape(shown, font: face) {
                SignShape.draw(shape, at: CGPoint(x: rect.minX, y: baseline), color: color)
            } else {
                NSAttributedString(string: shown, attributes: [.font: face, .foregroundColor: color]).draw(at: CGPoint(x: rect.minX, y: baseline - face.ascender))
            }

        case .listNumber(let label):
            let text = NSAttributedString(string: label, attributes: [.font: MarkdownStyler.numberFont, .foregroundColor: Theme.textTertiary])
            text.draw(at: CGPoint(x: rect.minX, y: baseline - MarkdownStyler.numberFont.ascender))

        case .frontmatter(let count, let attributes):
            let pill = NSRect(x: rect.minX, y: rect.minY, width: rect.width, height: 26)
            Theme.control.setFill()
            NSBezierPath(roundedRect: pill, xRadius: 7, yRadius: 7).fill()
            drawSymbol("list.bullet.rectangle", size: 12, color: Theme.textSecondary, center: CGPoint(x: pill.minX + 15, y: pill.midY))
            let text = NSAttributedString(string: frontmatterLabel(count, attributes: attributes), attributes: [.font: NSFont.systemFont(ofSize: 12, weight: .medium), .foregroundColor: Theme.textSecondary])
            text.draw(at: CGPoint(x: pill.minX + 28, y: pill.midY - 8))
        }

        if object.isBlock, isSelected(objectRange) {
            let ring = NSBezierPath(roundedRect: rect.insetBy(dx: 1, dy: 1), xRadius: 8, yRadius: 8)
            Theme.accent.withAlphaComponent(0.16).setFill()
            ring.fill()
            Theme.accent.setStroke()
            ring.lineWidth = 2
            ring.stroke()
        }
    }

    private func drawImage(url: URL?, source: String, range: NSRange, in rect: NSRect, radius: CGFloat) {
        guard let url, !filesOutOfReach, ImageStore.shared.size(of: url) != nil else {
            let name = ((source.removingPercentEncoding ?? source) as NSString).lastPathComponent
            drawPlaceholder(url == nil && source.hasPrefix("http") ? source : picturesOutOfReach ? name : "Picture not found: \(name)", symbol: "photo", in: rect)
            return
        }
        let image = ImageStore.shared.image(for: url, width: rect.width) { [weak self] in self?.source?.objectNeedsDisplay(range) }
        NSGraphicsContext.saveGraphicsState()
        NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).addClip()
        if let image {
            image.drawUpright(in: rect)
        } else {
            Theme.code.setFill()
            rect.fill()
        }
        NSGraphicsContext.restoreGraphicsState()
    }

    private func drawFileCard(url: URL?, name: String, range: NSRange, in rect: NSRect) {
        let card = NSBezierPath(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), xRadius: 10, yRadius: 10)
        Theme.card.setFill()
        card.fill()
        Theme.cardBorder.setStroke()
        card.lineWidth = 1
        card.stroke()
        let thumbRect = NSRect(x: rect.minX + 10, y: rect.minY + 8, width: 40, height: rect.height - 16)
        if let url, !filesOutOfReach, let thumb = ThumbnailStore.shared.thumbnail(for: url, size: CGSize(width: 80, height: 104), ready: { [weak self] in self?.source?.objectNeedsDisplay(range) }) {
            var size = thumb.size
            let scale = min(thumbRect.width / size.width, thumbRect.height / size.height)
            size = CGSize(width: size.width * scale, height: size.height * scale)
            thumb.drawUpright(in: NSRect(x: thumbRect.midX - size.width / 2, y: thumbRect.midY - size.height / 2, width: size.width, height: size.height))
        } else {
            // Until its thumbnail is ready, or for a file that's gone: its kind's icon, as the sidebar shows it.
            let kind = url.map { FileKind(url: $0, isDirectory: false) }
            drawSymbol(kind?.symbol ?? "doc", size: 22, color: kind?.tint ?? Theme.textTertiary, center: CGPoint(x: thumbRect.midX, y: thumbRect.midY))
        }
        let title = NSAttributedString(string: url.map { $0.deletingPathExtension().lastPathComponent } ?? name,
                                       attributes: [.font: NSFont.systemFont(ofSize: 14, weight: .semibold), .foregroundColor: url == nil ? Theme.textTertiary : Theme.text])
        title.draw(with: NSRect(x: rect.minX + 62, y: rect.minY + 13, width: rect.width - 76, height: 20), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
        guard let url else {
            NSAttributedString(string: "Not found", attributes: [.font: NSFont.systemFont(ofSize: 12.5), .foregroundColor: Theme.textTertiary])
                .draw(at: CGPoint(x: rect.minX + 62, y: rect.minY + 37))
            return
        }
        // The kind as a small badge, then size and date, as Lettera shows a file.
        let kind = url.pathExtension.isEmpty ? "FILE" : url.pathExtension.uppercased()
        let badgeText = NSAttributedString(string: kind, attributes: [.font: NSFont.systemFont(ofSize: 10.5, weight: .bold), .foregroundColor: Theme.textSecondary])
        let badgeSize = badgeText.size()
        let badge = NSRect(x: rect.minX + 62, y: rect.minY + 37, width: ceil(badgeSize.width) + 12, height: 18)
        Theme.control.setFill()
        NSBezierPath(roundedRect: badge, xRadius: 5, yRadius: 5).fill()
        badgeText.draw(at: CGPoint(x: badge.minX + 6, y: badge.midY - badgeSize.height / 2))
        let values = filesOutOfReach ? nil : try? url.resourceValues(forKeys: [.fileSizeKey, .contentModificationDateKey])
        var details: [String] = []
        if let size = values?.fileSize { details.append(ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file)) }
        if let date = values?.contentModificationDate { details.append(date.formatted(date: .abbreviated, time: .omitted)) }
        NSAttributedString(string: details.joined(separator: " · "), attributes: [.font: NSFont.systemFont(ofSize: 12.5), .foregroundColor: Theme.textTertiary])
            .draw(with: NSRect(x: badge.maxX + 8, y: rect.minY + 37, width: rect.maxX - badge.maxX - 20, height: 18), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
    }

    private func drawNoteEmbed(target: String, url: URL?, in rect: NSRect) {
        let card = NSBezierPath(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), xRadius: 10, yRadius: 10)
        Theme.card.setFill()
        card.fill()
        Theme.cardBorder.setStroke()
        card.lineWidth = 1
        card.stroke()
        // Out of reach, what it embeds may well be there, as its link would show: by its name.
        let missing = url == nil && !filesOutOfReach
        drawSymbol(missing ? "doc.badge.plus" : "doc.text", size: 13, color: missing ? Theme.textTertiary : Theme.accent, center: CGPoint(x: rect.minX + 22, y: rect.minY + 22))
        NSAttributedString(string: url?.deletingPathExtension().lastPathComponent ?? target, attributes: [.font: NSFont.systemFont(ofSize: 14, weight: .semibold), .foregroundColor: missing ? Theme.textTertiary : Theme.text])
            .draw(with: NSRect(x: rect.minX + 36, y: rect.minY + 13, width: rect.width - 52, height: 20), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
        var excerpt = missing ? "This note doesn't exist yet. Click to create it." : ""
        if let url, !filesOutOfReach, let text = source?.noteText(for: url), NoteSyntax(url: url) == .asciidoc {
            // AsciiDoc's markup would read badly, as the Markdown left in below doesn't: its first lines as plain text.
            excerpt = NotePoints.beginning(of: text, title: url.deletingPathExtension().lastPathComponent, maximumLength: 240, syntax: .asciidoc)
                .replacingOccurrences(of: "\n", with: "  ")
        } else if let url, !filesOutOfReach, let text = source?.noteText(for: url) {
            let lines = text.split(separator: "\n", omittingEmptySubsequences: true).prefix(4).map { line -> String in
                var line = String(line)
                while line.hasPrefix("#") || line.hasPrefix(">") || line.hasPrefix("- ") { line = String(line.drop(while: { "#>- ".contains($0) })) }
                return line
            }
            excerpt = lines.joined(separator: "  ")
        }
        let body = InlineRenderer.render(excerpt, font: NSFont.systemFont(ofSize: 13), color: Theme.textSecondary)
        body.draw(with: NSRect(x: rect.minX + 16, y: rect.minY + 42, width: rect.width - 32, height: rect.height - 52), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
    }

    /// The capsule after a to-do's words: its symbol and words in the accent colour on a tint of it, as a link to a
    /// note is, centred on the line's letters.
    private func drawTodoPill(_ pill: TodoPill, in rect: NSRect, baseline: CGFloat, body: NSFont) {
        let font = TodoPill.font(for: body)
        let color: NSColor = switch pill.tone {
        case .normal: Theme.accent
        case .overdue: .systemRed
        case .done: Theme.textTertiary
        case .quiet: Theme.textSecondary
        }
        let height = ceil(font.ascender - font.descender) + 5
        let middle = baseline - body.capHeight / 2
        let capsule = NSRect(x: rect.minX + TodoPill.gap, y: (middle - height / 2).rounded(), width: rect.width - TodoPill.gap - 1, height: height)
        let isDark = source?.isDarkAppearance == true
        (pill.tone == .done || pill.tone == .quiet ? Theme.control : color.withAlphaComponent(isDark ? 0.18 : 0.12)).setFill()
        NSBezierPath(roundedRect: capsule, xRadius: height / 2, yRadius: height / 2).fill()
        let symbolSize = pill.symbolSize(font)
        drawSymbol(pill.symbol, size: symbolSize * 0.82, color: color, center: CGPoint(x: capsule.minX + TodoPill.padding + symbolSize / 2 + 1, y: middle), weight: .semibold)
        let words = NSAttributedString(string: pill.label, attributes: [.font: font, .foregroundColor: color])
        words.draw(at: CGPoint(x: capsule.minX + TodoPill.padding + symbolSize + 2 + TodoPill.spacing, y: middle - font.capHeight / 2 - font.ascender + font.capHeight))
    }

    private func drawPlaceholder(_ text: String, symbol: String, in rect: NSRect) {
        Theme.code.setFill()
        NSBezierPath(roundedRect: rect, xRadius: 8, yRadius: 8).fill()
        drawSymbol(symbol, size: 15, color: Theme.textTertiary, center: CGPoint(x: rect.minX + 22, y: rect.midY))
        NSAttributedString(string: text, attributes: [.font: NSFont.systemFont(ofSize: 13), .foregroundColor: Theme.textTertiary])
            .draw(with: NSRect(x: rect.minX + 40, y: rect.midY - 9, width: rect.width - 52, height: 18), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine], context: nil)
    }

    /// A to-do's circle: a ring to do; filled with the accent colour and a tick cut out of it when done; grey with a
    /// cross when cancelled; half filled in progress; and with the symbol or the character of another of Obsidian's
    /// marks in it.
    private func drawCheckbox(_ mark: TaskMark, in box: NSRect) {
        let side = box.width
        switch mark {
        case .done, .cancelled:
            (mark == .done ? Theme.accent : Theme.faint).setFill()
            NSBezierPath(ovalIn: box).fill()
            let cut = NSBezierPath()
            if mark == .done {
                cut.move(to: CGPoint(x: box.minX + side * 0.28, y: box.midY + side * 0.01))
                cut.line(to: CGPoint(x: box.minX + side * 0.44, y: box.midY + side * 0.16))
                cut.line(to: CGPoint(x: box.minX + side * 0.73, y: box.midY - side * 0.16))
            } else {
                let arm = side * 0.17
                cut.move(to: CGPoint(x: box.midX - arm, y: box.midY - arm))
                cut.line(to: CGPoint(x: box.midX + arm, y: box.midY + arm))
                cut.move(to: CGPoint(x: box.midX + arm, y: box.midY - arm))
                cut.line(to: CGPoint(x: box.midX - arm, y: box.midY + arm))
            }
            cut.lineWidth = max(1.6, side * 0.09)
            cut.lineCapStyle = .round
            cut.lineJoinStyle = .round
            Theme.panel.setStroke()
            cut.stroke()
        default:
            let ring = NSBezierPath(ovalIn: box.insetBy(dx: 0.75, dy: 0.75))
            ring.lineWidth = 1.5
            (mark == .inProgress ? Theme.accent : Theme.faint).setStroke()
            ring.stroke()
            let center = CGPoint(x: box.midX, y: box.midY)
            if mark == .inProgress {
                // Its right half filled, as a pie half eaten.
                NSGraphicsContext.saveGraphicsState()
                NSBezierPath(rect: NSRect(x: box.midX, y: box.minY, width: side / 2, height: side)).addClip()
                Theme.accent.setFill()
                NSBezierPath(ovalIn: box.insetBy(dx: 3, dy: 3)).fill()
                NSGraphicsContext.restoreGraphicsState()
            } else if let symbol = mark.symbol {
                drawSymbol(symbol, size: side * 0.52, color: Theme.textSecondary, center: center, weight: .bold)
            } else if case .other(let character) = mark {
                let letter = NSAttributedString(string: String(character), attributes: [.font: NSFont.systemFont(ofSize: side * 0.6, weight: .semibold), .foregroundColor: Theme.textSecondary])
                let size = letter.size()
                letter.draw(at: CGPoint(x: center.x - size.width / 2, y: center.y - size.height / 2))
            }
        }
    }

    private func drawSymbol(_ name: String, size: CGFloat, color: NSColor, center: CGPoint, weight: NSFont.Weight = .medium) {
        guard let image = Self.symbol(name, size: size, color: color, weight: weight) else { return }
        let imageSize = image.size
        image.drawUpright(in: NSRect(x: center.x - imageSize.width / 2, y: center.y - imageSize.height / 2, width: imageSize.width, height: imageSize.height))
    }

    private static var symbols: [String: NSImage] = [:]

    /// A symbol drawn into pixels once (at three times its size), so it looks the same on screen, in a PNG and in a
    /// PDF, where a coloured symbol drawn as such comes out as a filled box.
    static func symbol(_ name: String, size: CGFloat, color: NSColor, weight: NSFont.Weight) -> NSImage? {
        #if os(macOS)
        let rgb = color.usingColorSpace(.sRGB) ?? color
        #else
        let rgb = color.resolvedColor(with: UITraitCollection.current)
        #endif
        let components = rgb.rgba
        let key = "\(name)|\(size)|\(weight.rawValue)|\(components.red)|\(components.green)|\(components.blue)|\(components.alpha)"
        if let cached = symbols[key] { return cached }
        #if os(iOS)
        let symbolWeight: UIImage.SymbolWeight = weight.rawValue >= NSFont.Weight.semibold.rawValue ? .semibold : weight.rawValue >= NSFont.Weight.medium.rawValue ? .medium : .regular
        let configuration = UIImage.SymbolConfiguration(pointSize: size, weight: symbolWeight).applying(UIImage.SymbolConfiguration(paletteColors: [rgb]))
        guard let vector = UIImage(systemName: name, withConfiguration: configuration) else { return nil }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        let image = UIGraphicsImageRenderer(size: vector.size, format: format).image { _ in vector.draw(at: .zero) }
        if symbols.count > 200 { symbols.removeAll() }
        symbols[key] = image
        return image
        #else
        let configuration = NSImage.SymbolConfiguration(pointSize: size, weight: weight).applying(.init(paletteColors: [rgb]))
        guard let vector = NSImage(systemSymbolName: name, accessibilityDescription: nil)?.withSymbolConfiguration(configuration) else { return nil }
        let scale: CGFloat = 3
        guard let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(ceil(vector.size.width * scale)), pixelsHigh: Int(ceil(vector.size.height * scale)),
                                            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { return nil }
        bitmap.size = vector.size
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        vector.draw(in: NSRect(origin: .zero, size: vector.size))
        NSGraphicsContext.restoreGraphicsState()
        let image = NSImage(size: vector.size)
        image.addRepresentation(bitmap)
        if symbols.count > 200 { symbols.removeAll() }
        symbols[key] = image
        return image
        #endif
    }

    // MARK: - Decorations

    /// All the characters that carry this decoration: it moves along with the text, so its run is where it is.
    func extent(of decoration: Decoration, around run: NSRange, key: NSAttributedString.Key = .notebookDecoration) -> NSRange {
        guard let storage = textStorage else { return run }
        var range = run
        var start = run.location
        while start > 0, (storage.attribute(key, at: start - 1, effectiveRange: &range) as AnyObject?) === decoration { start = range.location }
        var end = run.upperBound
        while end < storage.length, (storage.attribute(key, at: end, effectiveRange: &range) as AnyObject?) === decoration { end = range.upperBound }
        return NSRange(location: start, length: end - start)
    }

    private func drawDecoration(_ decoration: Decoration, range decorationRange: NSRange, container: NSTextContainer, origin: NSPoint) {
        guard let storage = textStorage, decorationRange.upperBound <= storage.length else { return }
        switch decoration.kind {
        case .codeBlock(let language, _, let preview):
            guard let box = blockRect(decorationRange, container: container, origin: origin) else { return }
            let path = NSBezierPath(roundedRect: box, xRadius: 8, yRadius: 8)
            Theme.code.setFill()
            path.fill()
            Theme.codeBorder.setStroke()
            path.lineWidth = 1
            NSBezierPath(roundedRect: box.insetBy(dx: 0.5, dy: 0.5), xRadius: 7.5, yRadius: 7.5).stroke()
            // The language in the corner while the fences are hidden.
            if !language.isEmpty, !(source?.isRevealed(decorationRange.location) ?? false), copyButtonBlock != decorationRange.location {
                let label = NSAttributedString(string: language, attributes: [.font: NSFont.systemFont(ofSize: 11, weight: .medium), .foregroundColor: Theme.textTertiary])
                let size = label.size()
                label.draw(at: CGPoint(x: box.maxX - size.width - 12, y: box.minY + 5))
            }
            if let preview { drawPreview(preview, range: decorationRange, under: box) }
        case .callout(let type):
            guard var box = blockRect(decorationRange, container: container, origin: origin) else { return }
            box = NSRect(x: box.minX, y: box.minY - 6, width: box.width, height: box.height + 12)
            let color = CalloutStyle.color(type)
            color.withAlphaComponent(source?.isDarkAppearance == true ? 0.14 : 0.09).setFill()
            NSBezierPath(roundedRect: box, xRadius: 8, yRadius: 8).fill()
        case .inlineCode:
            enumerateRects(decorationRange, container: container) { rect in
                let font = (storage.attribute(.font, at: decorationRange.location, effectiveRange: nil) as? NSFont) ?? EditorStyle.inlineMono
                let height = ceil(font.ascender - font.descender) + 4
                let box = NSRect(x: rect.minX - 3, y: rect.midY - height / 2, width: rect.width + 6, height: height).offsetBy(dx: origin.x, dy: origin.y)
                Theme.inlineCode.setFill()
                NSBezierPath(roundedRect: box, xRadius: 4, yRadius: 4).fill()
            }
        case .chip(let resolved):
            enumerateRects(decorationRange, container: container) { rect in
                let box = NSRect(x: rect.minX, y: rect.midY - 11, width: rect.width, height: 22).offsetBy(dx: origin.x, dy: origin.y)
                let path = NSBezierPath(roundedRect: box, xRadius: 5, yRadius: 5)
                if resolved {
                    Theme.accent.withAlphaComponent(source?.isDarkAppearance == true ? 0.18 : 0.12).setFill()
                    path.fill()
                } else {
                    let dashed = NSBezierPath(roundedRect: box.insetBy(dx: 0.5, dy: 0.5), xRadius: 5, yRadius: 5)
                    dashed.setLineDash([3, 2], count: 2, phase: 0)
                    dashed.lineWidth = 1
                    Theme.faint.setStroke()
                    dashed.stroke()
                }
            }
        case .highlight:
            enumerateRects(decorationRange, container: container) { rect in
                let font = (storage.attribute(.font, at: decorationRange.location, effectiveRange: nil) as? NSFont) ?? EditorStyle.body
                let height = ceil(font.ascender - font.descender) + 3
                let box = NSRect(x: rect.minX - 2, y: rect.midY - height / 2, width: rect.width + 4, height: height).offsetBy(dx: origin.x, dy: origin.y)
                Theme.highlight.setFill()
                NSBezierPath(roundedRect: box, xRadius: 3.5, yRadius: 3.5).fill()
            }
        }
    }

    /// The box drawn behind the block that this character is in, in the text view's coordinates.
    func blockBox(at index: Int, origin: NSPoint) -> NSRect? {
        guard let storage = textStorage, let container = textContainers.first, index < storage.length else { return nil }
        var run = NSRange()
        guard let decoration = storage.attribute(.notebookBlockDecoration, at: index, effectiveRange: &run) as? Decoration,
              case .codeBlock = decoration.kind else { return nil }
        return blockRect(extent(of: decoration, around: run, key: .notebookBlockDecoration), container: container, origin: origin)
    }

    /// Whether a run of text is the end of the note without a line break after it: TextKit leaves out the spacing after
    /// that last paragraph.
    private func endsWithoutSpacing(_ range: NSRange) -> Bool {
        guard let storage = textStorage, range.length > 0, range.upperBound >= storage.length else { return false }
        return (storage.string as NSString).character(at: storage.length - 1) != 10
    }

    /// The room the text takes, with the spacing after its last paragraph that TextKit leaves out when no line break
    /// ends the note: a diagram or formula being edited there shows what it makes in it.
    override func usedRect(for container: NSTextContainer) -> NSRect {
        var rect = super.usedRect(for: container)
        guard let storage = textStorage, endsWithoutSpacing(NSRange(location: 0, length: storage.length)) else { return rect }
        let style = storage.attribute(.paragraphStyle, at: storage.length - 1, effectiveRange: nil) as? NSParagraphStyle
        rect.size.height += style?.paragraphSpacing ?? 0
        return rect
    }

    /// From the top of a block's first line to the bottom of its last, without the spacing around it, across the
    /// whole width of the text.
    private func blockRect(_ range: NSRange, container: NSTextContainer, origin: NSPoint) -> NSRect? {
        guard let storage = textStorage, range.length > 0 else { return nil }
        let firstGlyph = glyphIndexForCharacter(at: range.location)
        let lastGlyph = glyphIndexForCharacter(at: max(range.location, range.upperBound - 1))
        guard firstGlyph < numberOfGlyphs else { return nil }
        let first = lineFragmentRect(forGlyphAt: firstGlyph, effectiveRange: nil)
        let last = lineFragmentRect(forGlyphAt: min(lastGlyph, numberOfGlyphs - 1), effectiveRange: nil)
        let firstStyle = storage.attribute(.paragraphStyle, at: range.location, effectiveRange: nil) as? NSParagraphStyle
        let lastStyle = storage.attribute(.paragraphStyle, at: max(range.location, range.upperBound - 1), effectiveRange: nil) as? NSParagraphStyle
        let top = first.minY + (firstStyle?.paragraphSpacingBefore ?? 0)
        let bottom = last.maxY - (endsWithoutSpacing(range) ? 0 : lastStyle?.paragraphSpacing ?? 0)
        let x = container.lineFragmentPadding
        return NSRect(x: origin.x + x, y: origin.y + top, width: container.size.width - x * 2, height: bottom - top)
    }

    /// A diagram or formula being edited, in the room left under its source (the last line's spacing).
    private func drawPreview(_ preview: Decoration.Preview, range decorationRange: NSRange, under box: NSRect) {
        guard let storage = textStorage else { return }
        let lastStyle = storage.attribute(.paragraphStyle, at: max(decorationRange.location, decorationRange.upperBound - 1), effectiveRange: nil) as? NSParagraphStyle
        let area = NSRect(x: box.minX, y: box.maxY + 12, width: box.width, height: max(0, (lastStyle?.paragraphSpacing ?? 0) - 22))
        switch preview {
        case .diagram(let diagram):
            if case .some(.some(let image)) = DiagramStore.diagram(diagram, isDark: source?.isDarkAppearance ?? false, ready: { [weak self] in self?.source?.objectNeedsLayout(decorationRange) }) {
                var size = image.size
                if size.width > area.width { size = CGSize(width: area.width, height: size.height * area.width / size.width) }
                image.drawUpright(in: NSRect(x: area.minX, y: area.minY, width: size.width, height: size.height))
            }
        case .math(let tex):
            if let math = MathStore.render(tex, display: true, size: EditorStyle.displayMathSize, color: Theme.text.resolved(dark: source?.isDarkAppearance ?? false)) {
                let size = math.image.size
                math.image.drawUpright(in: NSRect(x: area.minX + max(0, (area.width - size.width) / 2), y: area.minY, width: size.width, height: size.height))
            }
        }
    }

    /// The boxes around a run of text, one per line it is on, without the spaces at a line's end (which TextKit
    /// stretches to the edge of the text).
    private func enumerateRects(_ range: NSRange, container: NSTextContainer, _ body: (NSRect) -> Void) {
        guard let storage = textStorage else { return }
        let glyphs = glyphRange(forCharacterRange: range, actualCharacterRange: nil)
        guard glyphs.length > 0 else { return }
        let text = storage.string as NSString
        var rects: [NSRect] = []
        var glyph = glyphs.location
        while glyph < glyphs.upperBound {
            var line = NSRange()
            lineFragmentRect(forGlyphAt: glyph, effectiveRange: &line)
            var piece = NSIntersectionRange(line, glyphs)
            guard piece.length > 0 else { break }
            while piece.length > 0 {
                let character = characterIndexForGlyph(at: piece.upperBound - 1)
                let unit = text.character(at: character)
                if unit == 32 || unit == 10 || unit == 9 || propertyForGlyph(at: piece.upperBound - 1).contains(.controlCharacter) && isHidden(character) {
                    piece.length -= 1
                } else {
                    break
                }
            }
            while piece.length > 0, propertyForGlyph(at: piece.location).contains(.controlCharacter), isHidden(characterIndexForGlyph(at: piece.location)) {
                piece.location += 1
                piece.length -= 1
            }
            if piece.length > 0 {
                let rect = boundingRect(forGlyphRange: piece, in: container)
                if rect.width > 0.5 { rects.append(rect) }
            }
            glyph = line.upperBound
        }
        rects.forEach(body)
    }
}
