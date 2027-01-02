//
//  PreviewFindBar.swift
//  QLMarkdown
//

import Cocoa
@preconcurrency import WebKit

/// Find bar for the preview: the counterpart of the standard find bar of the editor.
class PreviewFindBar: NSView, NSSearchFieldDelegate {
    private let searchField = NSSearchField()
    private let resultLabel = NSTextField(labelWithString: "")
    private weak var webView: WKWebView?
    private let onClose: () -> Void
    /// `true` while the preview marks a match of this bar.
    private var marksMatch = false

    init(webView: WKWebView, onClose: @escaping () -> Void) {
        self.webView = webView
        self.onClose = onClose
        super.init(frame: .zero)
        // Without clipping the background is drawn beyond the bar and covers the preview.
        clipsToBounds = true

        let title = NSLocalizedString("Find", comment: "Find bar placeholder")
        searchField.placeholderString = title
        searchField.setAccessibilityLabel(title)
        searchField.delegate = self
        searchField.sendsSearchStringImmediately = true
        searchField.target = self
        searchField.action = #selector(searchChanged(_:))

        resultLabel.textColor = .secondaryLabelColor
        resultLabel.font = .systemFont(ofSize: NSFont.smallSystemFontSize)

        let previousTitle = NSLocalizedString("Find Previous", comment: "Find bar button")
        let nextTitle = NSLocalizedString("Find Next", comment: "Find bar button")
        let steps = NSSegmentedControl(
            images: [
                NSImage(systemSymbolName: "chevron.left", accessibilityDescription: previousTitle)!,
                NSImage(systemSymbolName: "chevron.right", accessibilityDescription: nextTitle)!,
            ],
            trackingMode: .momentary,
            target: self,
            action: #selector(step(_:))
        )
        steps.setToolTip(previousTitle, forSegment: 0)
        steps.setToolTip(nextTitle, forSegment: 1)

        let done = NSButton(title: NSLocalizedString("Done", comment: "Close the find bar"), target: self, action: #selector(close(_:)))
        done.bezelStyle = .rounded

        for control in [steps, done, searchField] as [NSControl] {
            control.controlSize = .small
            control.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
        }

        let stack = NSStackView(views: [searchField, resultLabel, steps, done])
        stack.spacing = 8
        stack.edgeInsets = NSEdgeInsets(top: 6, left: 8, bottom: 6, right: 8)
        stack.translatesAutoresizingMaskIntoConstraints = false
        searchField.setContentHuggingPriority(.defaultLow, for: .horizontal)
        resultLabel.setContentHuggingPriority(.required, for: .horizontal)
        addSubview(stack)
        let separator = NSBox()
        separator.boxType = .separator
        separator.translatesAutoresizingMaskIntoConstraints = false
        addSubview(separator)
        searchField.nextKeyView = steps
        steps.nextKeyView = done
        done.nextKeyView = searchField
        NSLayoutConstraint.activate([
            separator.leadingAnchor.constraint(equalTo: leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: trailingAnchor),
            separator.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor.windowBackgroundColor.setFill()
        dirtyRect.fill()
    }

    /// `true` while the keyboard focus is in the search field.
    var isEditing: Bool {
        guard let editor = window?.firstResponder as? NSView else {
            return false
        }
        return editor.isDescendant(of: self)
    }

    func focus() {
        // The applications share the searched text.
        if searchField.stringValue.isEmpty, let text = NSPasteboard(name: .find).string(forType: .string) {
            searchField.stringValue = text
        }
        window?.makeFirstResponder(searchField)
        searchField.selectText(nil)
    }

    func find(backwards: Bool = false) {
        let text = searchField.stringValue
        guard !text.isEmpty, let webView else {
            resultLabel.stringValue = ""
            clearMatch()
            return
        }
        marksMatch = true
        let configuration = WKFindConfiguration()
        configuration.backwards = backwards
        configuration.wraps = true
        webView.find(text, configuration: configuration) { [weak self] result in
            guard let self, self.searchField.stringValue == text else { return }
            self.resultLabel.stringValue = result.matchFound ? "" : NSLocalizedString("Not found", comment: "Find bar: no match")
            if !result.matchFound {
                NSAccessibility.post(element: self.resultLabel, notification: .announcementRequested, userInfo: [.announcement: self.resultLabel.stringValue, .priority: NSAccessibilityPriorityLevel.medium.rawValue])
            }
        }
    }

    /// The web view keeps the last match selected, with a colored mark on top of it. Only a search without a match removes the mark.
    /// Put the caret back afterwards, so that a new text is searched from the same place.
    private func clearMatch() {
        guard marksMatch, let webView else { return }
        marksMatch = false
        let save = "{ const s = getSelection(); window.qlmarkdownMatch = s.rangeCount ? [s.getRangeAt(0).startContainer, s.getRangeAt(0).startOffset] : null } null"
        let restore = "if (window.qlmarkdownMatch?.[0].isConnected) getSelection().collapse(...window.qlmarkdownMatch); window.qlmarkdownMatch = null"
        webView.evaluateJavaScript(save, in: nil, in: .defaultClient) { [weak self] _ in
            // Keep the mark of a search started in the meantime.
            guard self?.marksMatch != true else { return }
            webView.find("\u{10FFFD}\u{10FFFD}", configuration: WKFindConfiguration()) { [weak self] _ in
                guard self?.marksMatch != true else { return }
                webView.evaluateJavaScript(restore, in: nil, in: .defaultClient, completionHandler: nil)
            }
        }
    }

    private func dismiss() {
        // The field sends its text once more when it loses the focus, and the preview would mark the match again.
        searchField.action = nil
        clearMatch()
        onClose()
    }

    @objc private func searchChanged(_ sender: Any) {
        if !searchField.stringValue.isEmpty {
            let pasteboard = NSPasteboard(name: .find)
            pasteboard.clearContents()
            pasteboard.setString(searchField.stringValue, forType: .string)
        }
        find()
    }

    @objc private func step(_ sender: NSSegmentedControl) {
        find(backwards: sender.selectedSegment == 0)
    }

    @objc private func close(_ sender: Any) {
        dismiss()
    }

    func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
        switch selector {
        case #selector(insertNewline(_:)):
            find(backwards: NSApp.currentEvent?.modifierFlags.contains(.shift) ?? false)
        case #selector(cancelOperation(_:)):
            dismiss()
        default:
            return false
        }
        return true
    }

    /// The field editor claims the find commands of the menu, so handle them before the menu does.
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        guard isEditing, event.modifierFlags.contains(.command),
              event.modifierFlags.isDisjoint(with: [.option, .control]) else {
            return super.performKeyEquivalent(with: event)
        }
        switch event.charactersIgnoringModifiers?.lowercased() {
        case "f":
            focus()
        case "g":
            find(backwards: event.modifierFlags.contains(.shift))
        default:
            return super.performKeyEquivalent(with: event)
        }
        return true
    }
}
