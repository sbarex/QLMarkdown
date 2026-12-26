//
//  EditorScroll.swift
//  QLMarkdown
//

import Cocoa

/// Scroll position of a text view, expressed as a line of its text.
///
/// The line is taken at the reference point described in `PreviewScrollScript`.
class EditorScroll {
    private let textView: NSTextView
    private let clipView: NSClipView
    private var observers: [NSObjectProtocol] = []
    private var lastOrigin: CGFloat = 0
    private var lastSize: NSSize
    /// Line to keep when the text is wrapped again, `nil` until the first scroll.
    private var currentLine: Double?
    private var pendingRestore: DispatchWorkItem?
    private var isScrolling = false
    private var lineStarts: [Int]?

    /// - parameters:
    ///   - onScroll: Called with the current line when the user, or a command like Find, scrolls the text.
    init?(textView: NSTextView, onScroll: @escaping (Double) -> Void) {
        guard let clipView = textView.enclosingScrollView?.contentView else {
            return nil
        }
        self.textView = textView
        self.clipView = clipView
        lastSize = clipView.bounds.size
        clipView.postsBoundsChangedNotifications = true
        clipView.postsFrameChangedNotifications = true
        observers = [NSView.boundsDidChangeNotification, NSView.frameDidChangeNotification].map { name in
            NotificationCenter.default.addObserver(forName: name, object: clipView, queue: nil) { [weak self] _ in
                self?.clipViewDidChange(onScroll: onScroll)
            }
        }
    }

    deinit {
        observers.forEach(NotificationCenter.default.removeObserver)
    }

    private func clipViewDidChange(onScroll: (Double) -> Void) {
        if clipView.bounds.size != lastSize {
            lastSize = clipView.bounds.size
            restoreLine()
        }
        guard clipView.bounds.origin.y != lastOrigin else {
            return
        }
        lastOrigin = clipView.bounds.origin.y
        if !isScrolling, pendingRestore == nil, let line {
            currentLine = line
            onScroll(line)
        }
    }

    /// Another size wraps the text again and moves it: this is not a scroll of the user. Show the same
    /// line when the size is stable, because the layout of a long text is slow.
    private func restoreLine() {
        pendingRestore?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let self else { return }
            if let line = self.currentLine {
                self.scroll(toLine: line)
            }
            self.pendingRestore = nil
        }
        pendingRestore = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: work)
    }

    /// To be called when the text changes.
    func textDidChange() {
        lineStarts = nil
    }

    var lineCount: Int {
        return starts.count
    }

    var offset: CGFloat {
        return clipView.bounds.origin.y
    }

    /// Scroll without calling `onScroll`.
    func scroll(to offset: CGFloat) {
        if offset > 0 {
            completeLayout()
        }
        move(to: offset)
        currentLine = offset > 0 ? line : 1
    }

    private func move(to offset: CGFloat) {
        isScrolling = true
        defer { isScrolling = false }
        let bounds = NSRect(origin: NSPoint(x: clipView.bounds.origin.x, y: offset), size: clipView.bounds.size)
        clipView.scroll(to: clipView.constrainBoundsRect(bounds).origin)
        textView.enclosingScrollView?.reflectScrolledClipView(clipView)
    }

    func scroll(toLine line: Double) {
        currentLine = line
        completeLayout()
        let range = textView.frame.height - clipView.bounds.height
        guard range > 0, let y = position(ofLine: line) else {
            return
        }
        move(to: y * range / textView.frame.height)
    }

    /// The text is laid out in background: until the end the height of the view is provisional, and
    /// the clip view moves by itself after scrolling beyond it.
    private func completeLayout() {
        guard let container = textView.textContainer else {
            return
        }
        isScrolling = true
        defer { isScrolling = false }
        textView.layoutManager?.ensureLayout(for: container)
    }
    
    private var line: Double? {
        let range = textView.frame.height - clipView.bounds.height
        guard range > 0, let layoutManager = textView.layoutManager, let container = textView.textContainer else {
            return nil
        }
        let y = min(max(offset, 0), range) * textView.frame.height / range
        guard y < textView.frame.height - 1 else {
            return Double(lineCount + 1)
        }
        let glyph = layoutManager.glyphIndex(for: NSPoint(x: 0, y: y - textView.textContainerOrigin.y), in: container)
        let character = layoutManager.characterIndexForGlyph(at: glyph)
        // Last line that starts at or before the character.
        var low = 0, high = starts.count
        while high - low > 1 {
            let middle = (low + high) / 2
            if starts[middle] <= character { low = middle } else { high = middle }
        }
        guard let rect = rect(ofLine: low), rect.height > 0 else {
            return Double(low + 1)
        }
        return Double(low + 1) + min(max(Double((y - rect.minY) / rect.height), 0), 1)
    }

    private func position(ofLine line: Double) -> CGFloat? {
        guard line < Double(lineCount + 1) else {
            return textView.frame.height
        }
        let index = max(Int(line) - 1, 0)
        guard let rect = rect(ofLine: index) else {
            return nil
        }
        // The first line starts at the edge of the view, above the container inset.
        let top = index == 0 ? 0 : rect.minY
        return top + (rect.maxY - top) * CGFloat(max(line, 1) - Double(index + 1))
    }

    /// Area of a source line, which can wrap on more rows.
    private func rect(ofLine index: Int) -> NSRect? {
        guard let layoutManager = textView.layoutManager, let container = textView.textContainer else {
            return nil
        }
        // The view can move before the notification of the new text.
        let length = (textView.string as NSString).length
        let start = min(starts[index], length)
        let end = index + 1 < starts.count ? min(starts[index + 1], length) : length
        guard end > start else {
            return layoutManager.extraLineFragmentRect.offsetBy(dx: 0, dy: textView.textContainerOrigin.y)
        }
        let glyphs = layoutManager.glyphRange(forCharacterRange: NSRange(location: start, length: end - start), actualCharacterRange: nil)
        return layoutManager.boundingRect(forGlyphRange: glyphs, in: container).offsetBy(dx: 0, dy: textView.textContainerOrigin.y)
    }

    /// Offsets of the first character of each line.
    private var starts: [Int] {
        if let lineStarts {
            return lineStarts
        }
        // Only the line endings of cmark: AppKit breaks the lines on other characters too.
        let lineFeed = 0x0A as UInt16, carriageReturn = 0x0D as UInt16
        var list = [0]
        var previous: UInt16 = 0
        for (index, unit) in Array(textView.string.utf16).enumerated() {
            if previous == lineFeed || (previous == carriageReturn && unit != lineFeed) {
                list.append(index)
            }
            previous = unit
        }
        if previous == lineFeed || previous == carriageReturn {
            list.append((textView.string as NSString).length)
        }
        lineStarts = list
        return list
    }
}
