//
//  ViewController.swift
//  QLMarkdown
//
//  Created by sbarex on 09/12/20.
//

import Cocoa
@preconcurrency import WebKit
import OSLog
import UniformTypeIdentifiers

class ViewController: NSViewController {
    @objc dynamic var elapsedTimeLabel: String = ""
    
    
    @objc dynamic var headsExtension: Bool = Settings.factorySettings.headsExtension {
        didSet {
            guard oldValue != headsExtension else { return }
            isDirty = true
        }
    }
    @objc dynamic var tableExtension: Bool = Settings.factorySettings.tableExtension {
        didSet {
            guard oldValue != tableExtension else { return }
            isDirty = true
        }
    }
    @objc dynamic var admonitionExtension: Bool = Settings.factorySettings.admonitionExtension {
        didSet {
            guard oldValue != admonitionExtension else { return }
            isDirty = true
        }
    }
    @objc dynamic var autoLinkExtension: Bool = Settings.factorySettings.autoLinkExtension {
        didSet {
            guard oldValue != autoLinkExtension else { return }
            isDirty = true
        }
    }
    @objc dynamic var tagFilterExtension: Bool = Settings.factorySettings.tagFilterExtension {
        didSet {
            guard oldValue != tagFilterExtension else { return }
            isDirty = true
        }
    }
    @objc dynamic var taskListExtension: Bool = Settings.factorySettings.taskListExtension {
        didSet {
            guard oldValue != taskListExtension else { return }
            isDirty = true
        }
    }
    @objc dynamic var yamlExtension: Bool = Settings.factorySettings.yamlExtension != .disabled {
        didSet {
            guard oldValue != yamlExtension else { return }
            updateYamlPopup()
            isDirty = true
        }
    }
    @objc dynamic var yamlExtensionAll: Bool = Settings.factorySettings.yamlExtension == .allFiles {
        didSet {
            guard oldValue != yamlExtensionAll else { return }
            updateYamlPopup()
            isDirty = true
        }
    }
    
    @objc dynamic var strikethroughExtension: Bool = Settings.factorySettings.strikethroughExtension != .disabled {
        didSet {
            guard oldValue != strikethroughExtension else { return }
            isDirty = true
            updateStrikethroughPopup()
        }
    }
    dynamic var strikethroughDoubleTildeOption: Bool = Settings.factorySettings.strikethroughExtension == .double {
        didSet {
            guard oldValue != strikethroughDoubleTildeOption else { return }
            isDirty = true
            updateStrikethroughPopup()
        }
    }
    
    @objc dynamic var mentionExtension: Bool = Settings.factorySettings.mentionExtension {
        didSet {
            guard oldValue != mentionExtension else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var wikilinkExtension: Bool = Settings.factorySettings.wikilinkExtension {
        didSet {
            guard oldValue != wikilinkExtension else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var hashtagExtension: Bool = Settings.factorySettings.hashtagExtension {
        didSet {
            guard oldValue != hashtagExtension else { return }
            isDirty = true
        }
    }

    @objc dynamic var definitionListExtension: Bool = Settings.factorySettings.definitionListExtension {
        didSet {
            guard oldValue != definitionListExtension else { return }
            isDirty = true
        }
    }

    @objc dynamic var syntaxHighlightExtension: Bool = Settings.factorySettings.syntaxHighlightExtension {
        didSet {
            guard oldValue != syntaxHighlightExtension else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var syntaxLineNumbers: Bool = Settings.factorySettings.syntaxLineNumbersOption {
        didSet {
            guard oldValue != syntaxLineNumbers else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var syntaxWrapEnabled: Bool = Settings.factorySettings.syntaxWordWrapOption > 0 {
        didSet {
            guard oldValue != syntaxWrapEnabled else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var syntaxWrapCharacters: Int = Settings.factorySettings.syntaxWordWrapOption > 0 ? Settings.factorySettings.syntaxWordWrapOption : 80 {
        didSet {
            guard oldValue != syntaxWrapCharacters else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var syntaxTabsOption: Int = Settings.factorySettings.syntaxTabsOption {
        didSet {
            guard oldValue != syntaxTabsOption else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var mathExtension: Bool = Settings.factorySettings.mathExtension != .disabled {
        didSet {
            guard oldValue != mathExtension else { return }
            updateMathPopup()
            isDirty = true
        }
    }
    
    @objc dynamic var mathExtensionEmbed: Bool = Settings.factorySettings.mathExtension == .embed {
        didSet {
            guard oldValue != mathExtensionEmbed else { return }
            updateMathPopup()
            isDirty = true
        }
    }

    @objc dynamic var mermaidExtension: Bool = Settings.factorySettings.mermaidExtension != .disabled {
        didSet {
            guard oldValue != mermaidExtension else { return }
            updateMermaidPopup()
            isDirty = true
        }
    }
    
    @objc dynamic var mermaidExtensionEmbed: Bool = Settings.factorySettings.mermaidExtension == .embed {
        didSet {
            guard oldValue != mermaidExtensionEmbed else { return }
            updateMermaidPopup()
            isDirty = true
        }
    }

    @objc dynamic var highlightExtension: Bool = Settings.factorySettings.highlightExtension {
        didSet {
            guard oldValue != highlightExtension else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var subSuperScriptExtension: Bool = Settings.factorySettings.subExtension {
        didSet {
            guard oldValue != subSuperScriptExtension else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var alertExtension: Bool = Settings.factorySettings.alertExtension {
        didSet {
            guard oldValue != alertExtension else { return }
            isDirty = true
        }
    }

    @objc dynamic var emojiExtension: Bool = Settings.factorySettings.emojiExtension != .disabled {
        didSet {
            guard oldValue != emojiExtension else { return }
            updateEmojiPopup()
            isDirty = true
        }
    }
    @objc dynamic var emojiImageOption: Bool = Settings.factorySettings.emojiExtension == .images {
        didSet {
            guard oldValue != emojiImageOption else { return }
            updateEmojiPopup()
            isDirty = true
        }
    }
    
    @objc dynamic var inlineImageExtension: Bool = Settings.factorySettings.inlineImageExtension {
        didSet {
            guard oldValue != inlineImageExtension else { return }
            isDirty = true
            if inlineImageExtension {
                self.unsafeHTMLOption = true
            }
        }
    }
    
    @objc dynamic var hardBreakOption: Bool = Settings.factorySettings.hardBreakOption {
        didSet {
            guard oldValue != hardBreakOption else { return }
            isDirty = true
        }
    }
    @objc dynamic var noSoftBreakOption: Bool = Settings.factorySettings.noSoftBreakOption {
        didSet {
            guard oldValue != noSoftBreakOption else { return }
            isDirty = true
        }
    }
    @objc dynamic var unsafeHTMLOption: Bool = Settings.factorySettings.unsafeHTMLOption {
        didSet {
            guard oldValue != unsafeHTMLOption else { return }
            isDirty = true
        }
    }
    @objc dynamic var validateUTFOption: Bool = Settings.factorySettings.validateUTFOption {
        didSet {
            guard oldValue != validateUTFOption else { return }
            isDirty = true
        }
    }
    @objc dynamic var smartQuotesOption: Bool = Settings.factorySettings.smartQuotesOption {
        didSet {
            guard oldValue != smartQuotesOption else { return }
            isDirty = true
        }
    }
    @objc dynamic var footnotesOption: Bool = Settings.factorySettings.footnotesOption {
        didSet {
            guard oldValue != footnotesOption else { return }
            isDirty = true
        }
    }
    @objc dynamic var tableOfContentsOption: Bool = Settings.factorySettings.tableOfContentsOption {
        didSet {
            guard oldValue != tableOfContentsOption else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var debugMode: Bool = Settings.factorySettings.debug {
        didSet {
            guard oldValue != debugMode else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var renderAsCode: Bool = Settings.factorySettings.renderAsCode {
        didSet {
            guard oldValue != renderAsCode else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var qlWindowSizeCustomized: Bool = false {
        didSet {
            guard oldValue != qlWindowSizeCustomized else { return }
            isDirty = true
            qlWindowSizePopupButton.selectItem(at: qlWindowSizeCustomized ? 1 : 0)
        }
    }
    @objc dynamic var qlWindowWidth: Int = Int(Settings.factorySettings.qlWindowSize.width) {
        didSet {
            guard oldValue != qlWindowWidth else { return }
            isDirty = true
        }
    }
    @objc dynamic var qlWindowHeight: Int = Int(Settings.factorySettings.qlWindowSize.height) {
        didSet {
            guard oldValue != qlWindowHeight else { return }
            isDirty = true
        }
    }

    
    @objc dynamic var useBaseFontSize: Bool = Settings.factorySettings.baseFontSize > 0 {
        didSet {
            guard oldValue != useBaseFontSize else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var baseFontSize: CGFloat = Settings.factorySettings.baseFontSize {
        didSet {
            guard oldValue != baseFontSize else { return }
            isDirty = true
        }
    }
    
    @objc dynamic var customCSSOverride: Bool = Settings.factorySettings.customCSSOverride {
        didSet {
            guard oldValue != customCSSOverride else { return }
            isDirty = true
            styleExtendPopup.selectItem(at: customCSSOverride ? 1 : 0)
        }
    }
    @objc dynamic var customCSSFile: URL? = Settings.factorySettings.customCSS {
        didSet {
            guard oldValue != customCSSFile else { return }
            isDirty = true
            updateCustomCSSPopup()
        }
    }
    
    internal var pauseAutoSave = 0 {
        didSet {
            if pauseAutoSave == 0 && isDirty && isLoaded && isAutoSaving {
                saveAction(self)
            }
        }
    }
    
    @objc dynamic var isAutoSaving: Bool {
        get {
            return UserDefaults.standard.value(forKey: "auto-save") as? Bool ?? true
        }
        set {
            guard newValue != isAutoSaving else { return }
            
            self.willChangeValue(forKey: "isAutoSaving")
            UserDefaults.standard.setValue(newValue, forKey: "auto-save")
            self.didChangeValue(forKey: "isAutoSaving")
            
            if newValue && isDirty && pauseAutoSave == 0 {
                saveAction(self)
            }
        }
    }
    
    @objc dynamic var isAboutVisible: Bool = Settings.factorySettings.about {
        didSet {
            guard oldValue != isAboutVisible else { return }
            isDirty = true
        }
    }
    
    var firstView = true
    
    func initStylesPopup(resetStyles: Bool = false) {
        stylesPopup.removeAllItems()
        // Standard CSS
        stylesPopup.addItem(withTitle: NSLocalizedString("GitHub ( Default )", comment: "default theme"))
        stylesPopup.lastItem?.tag = -100
        
        // stylesPopup.addItem(withTitle: "None")
        // stylesPopup.lastItem?.tag = -101
        
        stylesPopup.menu?.addItem(NSMenuItem.separator())
        
        // Actions
        stylesPopup.addItem(withTitle: NSLocalizedString("Open Application support themes folder", comment: ""))
        stylesPopup.lastItem?.tag = -4
        
        stylesPopup.addItem(withTitle: NSLocalizedString("Reveal CSS in Finder", comment: ""))
        stylesPopup.lastItem?.tag = -6
        stylesPopup.lastItem?.isAlternate = true
        stylesPopup.lastItem?.keyEquivalentModifierMask = [.option]
        
        stylesPopup.addItem(withTitle: NSLocalizedString("Refresh", comment: "refresh css list"))
        stylesPopup.lastItem?.tag = -5
        
        stylesPopup.menu?.addItem(NSMenuItem.separator())
        
        stylesPopup.addItem(withTitle: NSLocalizedString("Import…", comment: "import a css"))
        stylesPopup.lastItem?.tag = -2
        stylesPopup.lastItem?.toolTip = NSLocalizedString("Import a CSS file into the standard themes folder.", comment: "tooltip")
        
        stylesPopup.addItem(withTitle: NSLocalizedString("Browse…", comment: "browse a css file"))
        stylesPopup.lastItem?.tag = -1
        stylesPopup.lastItem?.isAlternate = true
        stylesPopup.lastItem?.keyEquivalentModifierMask = [.option]
        stylesPopup.lastItem?.toolTip = NSLocalizedString("Use a custom CSS file without importing into the standard themes folder.", comment: "browse button tooltip")

        let custom_styles = Settings.getAvailableStyles(resetCache: resetStyles)
        for url in custom_styles {
            addStyleSheet(url)
        }
        
        // stylesPopup.menu?.insertItem(NSMenuItem.separator(), at: stylesPopup.numberOfItems-6)
    }
    
    
    @discardableResult
    internal func addStyleSheet(_ file: URL) -> Int {
        let name: String
        let standalone: Bool
        if let folder = Settings.stylesFolder?.path, file.path.hasPrefix(folder) {
            name = String(file.path.dropFirst(folder.count + 1))
            standalone = true
        } else {
            name = file.path
            standalone = false
        }
        
        var index = 1
        while stylesPopup.item(at: index)?.tag ?? -1 >= 0 {
            index += 1
        }
        index -= 1
        stylesPopup.insertItem(withTitle: name, at: index)
        if standalone {
            stylesPopup.menu?.item(at: index)?.tag = 1
        }
        
        if index > 0 && !(stylesPopup.item(at: 1)?.isSeparatorItem ?? true) {
            stylesPopup.menu?.insertItem(NSMenuItem.separator(), at: 1)
            index += 1
        }
        if !(stylesPopup.item(at: index+1)?.isSeparatorItem ?? true) {
            stylesPopup.menu?.insertItem(NSMenuItem.separator(), at: index+1)
        }
        return index
    }
    
    func updateCustomCSSPopup() {
        if let style = customCSSFile {
            guard style.lastPathComponent != "-" else {
                self.stylesPopup.selectItem(withTag: -101)
                return
            }
            let base = Settings.stylesFolder
            if let index = stylesPopup.itemArray.firstIndex(where: {
                guard !$0.isSeparatorItem && $0.tag >= 0 else {
                    return false
                }
                let file: String
                if $0.tag == 1, let base = base {
                    file = base.appendingPathComponent($0.title).path
                } else {
                    file = $0.title
                }
                return file == style.path }) {
                self.stylesPopup.selectItem(at: index)
            } else {
                let i = addStyleSheet(style)
                self.stylesPopup.selectItem(at: i)
            }
        } else {
            self.stylesPopup.selectItem(at: 0)
        }
    }
    
    var autoRefresh: Bool {
        get {
            return UserDefaults.standard.value(forKey: "auto-refresh") as? Bool ?? true
        }
        set {
            UserDefaults.standard.setValue(newValue, forKey: "auto-refresh")
            if newValue {
                doRefresh(self)
            }
        }
    }
    
    internal var pauseAutoRefresh = 0 {
        didSet {
            guard pauseAutoRefresh == 0 else {
                return
            }
            if isDirty && isLoaded {
                if autoRefresh {
                    self.refresh(self)
                }
                if isAutoSaving {
                    self.saveAction(self)
                }
            }
        }
    }
    
    internal var lockDirty = false
    
    internal var isDirty = false {
        didSet {
            updateDocumentEdited()
            if isDirty && autoRefresh && isLoaded && pauseAutoRefresh == 0 {
                self.refresh(self)
            }
            if isDirty && isAutoSaving && isLoaded && pauseAutoSave == 0 {
                self.saveAction(self)
            }
            
            if !lockDirty && (oldValue != isDirty || isDirty) {
                isValid = updateSettings().checkValid()
            }
        }
    }
    internal var isLoaded = false
    
    @objc dynamic var isValid = true
    
    @IBOutlet weak var tabView: NSTabView!
    @IBOutlet weak var tabViewLeftConstraint: NSLayoutConstraint!
    
    @IBOutlet weak var webViewContainer: NSView!
    var webView: WKWebView!
    @IBOutlet weak var textView: NSTextView!
    @IBOutlet weak var stylesPopup: NSPopUpButton!
    @IBOutlet weak var appearancePopup: NSPopUpButton!
    
    @IBOutlet weak var styleExtendPopup: NSPopUpButton!
    
    @IBOutlet weak var strikethroughPopupButton: NSPopUpButton!
    @IBOutlet weak var emojiPopupButton: NSPopUpButton!
    @IBOutlet weak var yamlPopupButton: NSPopUpButton!
    @IBOutlet weak var highlightPopupButton: NSPopUpButton!
    
    @IBOutlet weak var mathPopupButton: NSPopUpButton!
    @IBOutlet weak var mermaidPopupButton: NSPopUpButton!
    
    @IBOutlet weak var unsafeButton: NSButton!
    
    @IBOutlet weak var progressIndicator: NSProgressIndicator!
    
    @IBOutlet weak var appearanceButton: NSButton!
    
    @IBOutlet weak var qlWindowSizePopupButton: NSPopUpButton!
    
    @IBOutlet weak var fontSizeField: NSTextField!
    @IBOutlet weak var fontSizeStepper: NSStepper!
    
    var byteFormatter = ByteCountFormatter()
    
    /// `true` when the editor has changes not saved to `markdown_file`.
    var edited: Bool = false {
        didSet {
            updateDocumentEdited()
        }
    }
    fileprivate var markdown_source: DispatchSourceFileSystemObject?
    fileprivate var pendingReload: DispatchWorkItem?
    fileprivate var pendingRefresh: DispatchWorkItem?
    /// Text of `markdown_file` as last read from, or written to, the disk. `nil` if the file could not be read.
    fileprivate var savedText: String?
    fileprivate var isAskingToReload = false
    var markdown_file: URL? {
        didSet {
            loadText()
            self.textView.setSelectedRange(NSRange(location: 0, length: 0))
            editorScroll?.scroll(to: initialPosition.editor)
            prev_scroll = initialPosition.preview
            initialPosition = (0, 0)
            
            if isLoaded {
                doRefresh(self)
            }
            (self.view.window?.windowController as? PreferencesWindowController)?.updateSubtitle()
        }
    }
    
    /// Positions of the editor and of the preview for the next `markdown_file`.
    fileprivate var initialPosition: (editor: CGFloat, preview: Double) = (0, 0)
    /// Vertical position of the preview.
    internal var prev_scroll: Double = 0
    fileprivate var editorScroll: EditorScroll?
    /// Anchor to show after the next rendering.
    fileprivate var pendingFragment: String?
    fileprivate var lastRenderTime: Double = 0
    /// Identifier of the page loaded in the preview, see `PreviewScrollScript`.
    fileprivate var previewPage = 0
    /// Line still to be shown by the preview, `nil` if there is nothing to do.
    fileprivate var pendingPreviewLine: Double?
    fileprivate var isScrollingPreview = false
    /// `true` when the preview followed a link to a file that is not a Markdown document.
    fileprivate var previewLeftDocument = false
    
    /// Position in the chain of the followed links.
    struct HistoryEntry {
        let file: URL
        let previewScroll: Double
        let editorOffset: CGFloat
    }
    fileprivate var backHistory: [HistoryEntry] = []
    fileprivate var forwardHistory: [HistoryEntry] = []
    
    fileprivate var findBar: PreviewFindBar?
    fileprivate var webViewBottomConstraint: NSLayoutConstraint?
    
    deinit {
        self.markdown_source?.cancel()
    }
    
    @IBAction func doDirty(_ sender: Any) {
        isDirty = true
    }
    
    @IBAction func handleAppearancePopup(_ sender: NSPopUpButton) {
        isDirty = true
    }
    
    @IBAction func handleAppearanceChange(_ sender: NSButton) {
        let dark = sender.state == .on
        self.view.window?.appearance = NSAppearance(named: dark ? NSAppearance.Name.darkAqua : NSAppearance.Name.aqua)
        sender.toolTip = dark ? NSLocalizedString("Switch to light appearance.", comment: "") : NSLocalizedString("Switch to dark appearance.", comment: "")
        self.doRefresh(sender)
    }
    
    @IBAction func doStyleOverrideChange(_ sender: NSPopUpButton) {
        self.customCSSOverride = sender.indexOfSelectedItem == 1
    }
    
    @IBAction func handleStrikethroughPopup(_ sender: NSPopUpButton) {
        let tag = sender.selectedTag()
        if tag == -1 {
            self.strikethroughExtension = false
        } else {
            pauseAutoRefresh += 1
            self.strikethroughExtension = true
            self.strikethroughDoubleTildeOption = tag == 2
            pauseAutoRefresh -= 1
        }
    }
    
    func updateStrikethroughPopup() {
        if !strikethroughExtension {
            strikethroughPopupButton.title = NSLocalizedString("Strikethrough", comment: "")
        } else {
            strikethroughPopupButton.title = String.localizedStringWithFormat(NSLocalizedString("Strikethrough (%@)", comment: ""), self.strikethroughDoubleTildeOption ? "~~" : "~")
        }
    }
    
    @IBAction func handleEmojiPopup(_ sender: NSPopUpButton) {
        let tag = sender.selectedTag()
        if tag == -1 {
            self.emojiExtension = false
        } else {
            pauseAutoRefresh += 1
            self.emojiExtension = true
            self.emojiImageOption = tag == 2
            pauseAutoRefresh -= 1
        }
    }
    
    func updateEmojiPopup() {
        if !emojiExtension {
            emojiPopupButton.title = NSLocalizedString("Emoji", comment: "emoji button caption")
        } else if self.emojiImageOption {
            emojiPopupButton.title = NSLocalizedString("Emoji (images)", comment: "emoji images button caption")
        } else {
            emojiPopupButton.title = NSLocalizedString("Emoji (font)", comment: "emoji font button caption")
        }
    }
    
    @IBAction func handleYamlPopup(_ sender: NSPopUpButton) {
        let tag = sender.selectedTag()
        if tag == -1 {
            self.yamlExtension = false
        } else {
            pauseAutoRefresh += 1
            self.yamlExtension = true
            self.yamlExtensionAll = tag == 2
            pauseAutoRefresh -= 1
        }
    }
    
    func updateYamlPopup() {
        if !yamlExtension {
            yamlPopupButton.title = NSLocalizedString("YAML header", comment: "YAML button title")
        } else if self.yamlExtensionAll {
            yamlPopupButton.title = NSLocalizedString("YAML header (all files)", comment: "YAML all files button title")
        } else {
            yamlPopupButton.title = NSLocalizedString("YAML header (.rmd, .qmd files)", comment: "YAML rmd button title")
        }
    }
    
    @IBAction func handleSyntaxHighlightMenu(_ menuItem: NSMenuItem) {
        switch menuItem.identifier?.rawValue {
        case "mnu_highlight_ln":
            self.syntaxLineNumbers = !self.syntaxLineNumbers
        case "mnu_highlight_tab_0", "mnu_highlight_tab_2", "mnu_highlight_tab_4", "mnu_highlight_tab_8":
            self.syntaxTabsOption = menuItem.tag
        case "mnu_highlight_ww_0":
            self.syntaxWrapEnabled = false
        case "mnu_highlight_ww_80", "mnu_highlight_ww_120", "mnu_highlight_ww_custom":
            self.syntaxWrapEnabled = true
            self.syntaxWrapCharacters = menuItem.tag
        case "mnu_highlight_ww_x":
            if let v = getNumber(message: NSLocalizedString("Set a word wrap after this number of chars:", comment: "work wrap prompt"), value: 80) {
                self.syntaxWrapCharacters = v
            }
        case "mnu_highlight_on":
            self.syntaxHighlightExtension = true
        case "mnu_highlight_off":
            self.syntaxHighlightExtension = false
        default:
            break
        }
    }
    
    func getNumber(message: String, informativeText: String = "", value: Int) -> Int? {
        let alert = NSAlert()
        alert.messageText = message
        alert.informativeText = informativeText
        alert.addButton(withTitle: NSLocalizedString("OK", comment: "OK button")).keyEquivalent = "\r"
        alert.addButton(withTitle: NSLocalizedString("Cancel", comment: "Cancel button")).keyEquivalent = "\u{1b}"
        
        let input = NSTextField(frame: NSRect(x: 0, y: 0, width: 200, height: 24))
        input.integerValue = value
        
        let formatter = NumberFormatter()
        formatter.allowsFloats = false
        input.formatter = formatter
        
        alert.accessoryView = input
        
        DispatchQueue.main.async {
            alert.window.makeFirstResponder(input)
        }
        
        if alert.runModal() == .alertFirstButtonReturn {
            return input.integerValue
        } else {
            return nil
        }
    }
    
    func handleJSExtensionPopup(_ sender: NSPopUpButton, `extension`: inout Bool, extensionEmbedded: inout Bool) {
        let tag = sender.selectedTag()
        
        if tag == -1 /* disabled */ {
            `extension` = false
        } else {
            pauseAutoRefresh += 1
            `extension` = true
            extensionEmbedded = tag == 1
            pauseAutoRefresh -= 1
        }
    }
    
    @IBAction func handleMathPopup(_ sender: NSPopUpButton) {
        handleJSExtensionPopup(sender, extension: &self.mathExtension, extensionEmbedded: &self.mathExtensionEmbed,)
    }
    
    func updateMathPopup() {
        if !mathExtension {
            mathPopupButton.title = NSLocalizedString("Math extension", comment: "Math button caption")
        } else if self.mathExtensionEmbed {
            mathPopupButton.title = NSLocalizedString("Math extension (embedded)", comment: "Math embedded button caption")
        } else {
            mathPopupButton.title = NSLocalizedString("Math extension (linked)", comment: "Math linked button caption")
        }
    }
    
    @IBAction func handleMermaidPopup(_ sender: NSPopUpButton) {
        handleJSExtensionPopup(sender, extension: &self.mermaidExtension, extensionEmbedded: &self.mermaidExtensionEmbed)
    }
    
    func updateMermaidPopup() {
        if !mermaidExtension {
            mermaidPopupButton.title = NSLocalizedString("Mermaid diagram", comment: "Mermaid button caption")
        } else if self.mermaidExtensionEmbed {
            mermaidPopupButton.title = NSLocalizedString("Mermaid diagram (embedded)", comment: "Mermaid embedded button caption")
        } else {
            mermaidPopupButton.title = NSLocalizedString("Mermaid diagram (linked)", comment: "Mermaid linked button caption")
        }
    }
    
    /// Markdown document linked by the preview, `nil` if the link points to something else.
    static func markdownDocument(for url: URL) -> URL? {
        guard url.isFileURL else {
            return nil
        }
        let file = URL(fileURLWithPath: url.path).standardizedFileURL
        // A wikilink usually omits the extension. The links inside the document have the URL of its folder.
        let candidates = url.hasDirectoryPath ? [] : [file, file.appendingPathExtension("md")]
        for candidate in candidates where isMarkdownFile(candidate) {
            var isDirectory: ObjCBool = false
            if FileManager.default.fileExists(atPath: candidate.path, isDirectory: &isDirectory), !isDirectory.boolValue {
                return candidate
            }
        }
        return nil
    }
    
    static func isMarkdownFile(_ url: URL) -> Bool {
        return ["md", "markdown", "rmd", "qmd", "mdx", "mdc"].contains(url.pathExtension.lowercased())
    }
    
    /**
     * Open a Markdown file.
     *
     * Opening again the current file keeps the scroll positions, and the unsaved changes if the file is not changed on the disk.
     * - parameters:
     *   - file: File to open.
     *   - history: `true` to be able to return to the current document with `showPreviousDocument`.
     *   - fragment: Anchor to show.
     */
    @discardableResult
    func openMarkdown(file: URL, history: Bool = false, fragment: String? = nil) -> Bool {
        if let current = markdown_file, current.resolvingSymlinksInPath().path == file.resolvingSymlinksInPath().path, savedText != nil {
            if edited, Self.readText(of: file) != savedText, !confirmDiscardChanges() {
                return false
            }
            pendingFragment = fragment
            if !reloadIfChanged() {
                if previewLeftDocument {
                    doRefresh(self)
                } else if let fragment {
                    pendingFragment = nil
                    showAnchor(fragment)
                }
            }
            return true
        }
        guard confirmDiscardChanges() else {
            return false
        }
        if history {
            if let entry = currentHistoryEntry {
                backHistory.append(entry)
            }
        } else {
            backHistory = []
        }
        forwardHistory = []
        pendingFragment = fragment
        self.markdown_file = file
        updateHistoryButtons()
        return true
    }
    
    /// Ask to discard the unsaved changes of the editor.
    private func confirmDiscardChanges() -> Bool {
        if edited {
            let alert = NSAlert()
            alert.messageText = NSLocalizedString("The current markdown file has been modified.\nAre you sure to replace it?", comment: "")
            alert.alertStyle = .warning
            alert.addButton(withTitle: NSLocalizedString("OK", comment: "OK button")).keyEquivalent = "\r"
            alert.addButton(withTitle: NSLocalizedString("Cancel", comment: "Cancel button")).keyEquivalent = "\u{1b}"
            let r = alert.runModal()
            guard r == .alertFirstButtonReturn else {
                return false
            }
        }
        return true
    }
    
    private static func readText(of file: URL) -> String? {
        return try? String(contentsOf: file, encoding: .utf8)
    }
    
    /// Show the contents of `markdown_file` in the editor.
    private func loadText() {
        pendingRefresh?.cancel()
        // Watch the file before reading it, to not miss a change made in between.
        startMonitorFile()
        if let file = markdown_file {
            savedText = Self.readText(of: file)
            self.textView.string = savedText ?? String.localizedStringWithFormat(NSLocalizedString("** Error loading file *%@*! **", comment: ""), file.path)
        } else {
            savedText = nil
            self.textView.string = ""
        }
        if let storage = self.textView.textStorage {
            // The undo actions refer to the replaced text.
            self.textView.undoManager?.removeAllActions(withTarget: storage)
        }
        editorScroll?.textDidChange()
        edited = false
    }
    
    /// Load the file again if its contents are changed on the disk. The positions of the editor and of the preview do not change.
    /// - parameters:
    ///   - force: Replace the text of the editor even if the file is not changed.
    @discardableResult
    fileprivate func reloadIfChanged(force: Bool = false) -> Bool {
        guard let file = markdown_file else {
            return false
        }
        guard force || Self.readText(of: file) != savedText else {
            startMonitorFile()
            return false
        }
        let offset = editorScroll?.offset ?? 0
        let selection = textView.selectedRange()
        loadText()
        let length = (textView.string as NSString).length
        textView.setSelectedRange(NSRange(location: min(selection.location, length), length: 0))
        editorScroll?.scroll(to: offset)
        doRefresh(self)
        return true
    }
    
    @IBAction func openDocument(_ sender: Any) {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false
        panel.canCreateDirectories = false
        panel.allowsMultipleSelection = false
        if #available(macOS 27, *) {
            panel.allowedContentTypes = [.markdown]
        } else {
            panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .data]
        }
        panel.message = NSLocalizedString("Select a Markdown file to preview", comment: "")
        
        let result = panel.runModal()
        
        guard result.rawValue == NSApplication.ModalResponse.OK.rawValue, let src = panel.url else {
            return
        }
        
        self.openMarkdown(file: src)
    }
    
    @IBAction func exportMarkdown(_ sender: Any) {
        if let dst = chooseMarkdownDestination() {
            _ = self.exportCurrentMarkdown(to: dst)
        }
    }
    
    private func chooseMarkdownDestination() -> URL? {
        let savePanel = NSSavePanel()
        savePanel.canCreateDirectories = true
        savePanel.showsTagField = false
        var types: [UTType] = []
        if #available(macOS 27, *) {
            types.append(.markdown)
        } else {
            types.append(UTType(filenameExtension: "md") ?? .data)
        }
        if let t = UTType(filenameExtension: "rmd") {
            types.append(t)
        }
        if let t = UTType(filenameExtension: "qmd") {
            types.append(t)
        }
        savePanel.allowedContentTypes = types
        savePanel.allowsOtherFileTypes = true
        
        savePanel.isExtensionHidden = false
        savePanel.nameFieldStringValue = self.markdown_file?.lastPathComponent ?? "markdown.md"
        if !isBundledDocument {
            savePanel.directoryURL = self.markdown_file?.deletingLastPathComponent()
        }
        savePanel.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.modalPanelWindow)))
        
        let result = savePanel.runModal()
        
        return result == .OK ? savePanel.url : nil
    }
    
    func exportCurrentMarkdown(to dst: URL) -> Bool {
        do {
            do {
                try Self.write(self.textView.string, to: dst)
            } catch let error as CocoaError where Self.isPermissionDenied(error) {
                // The user has already confirmed in the save panel to replace the file.
                try Self.replace(dst, with: self.textView.string)
            }
        } catch {
            let alert = NSAlert()
            alert.alertStyle = .critical
            alert.messageText = NSLocalizedString("Unable to export the Markdown source!", comment: "")
            alert.informativeText = error.localizedDescription
            alert.addButton(withTitle: NSLocalizedString("Close", comment: "")).keyEquivalent = "\u{1b}"
            alert.runModal()
            return false
        }
        return true
    }
    
    /// Write the text preserving the metadata of an existing file, like the Finder tags and comments, which are lost with an atomic write.
    static func write(_ text: String, to url: URL) throws {
        let data = Data(text.utf8)
        let destination = url.resolvingSymlinksInPath()
        let manager = FileManager.default
        guard manager.fileExists(atPath: destination.path) else {
            try data.write(to: destination)
            return
        }
        do {
            let folder = try manager.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: destination, create: true)
            defer {
                try? manager.removeItem(at: folder)
            }
            let temporary = folder.appendingPathComponent(destination.lastPathComponent)
            try data.write(to: temporary)
            _ = try manager.replaceItemAt(destination, withItemAt: temporary)
        } catch CocoaError.fileWriteOutOfSpace {
            // Do not truncate the file.
            throw CocoaError(.fileWriteOutOfSpace)
        } catch {
            // The folder of the file is not writable, but the file can be.
            try data.write(to: destination)
        }
    }
    
    /// Replace a file that the user may not change, like a file of another user in a shared folder. The folder must allow it.
    /// The new file belongs to the current user and inherits the access rights of the folder.
    static func replace(_ url: URL, with text: String) throws {
        let destination = url.resolvingSymlinksInPath()
        let manager = FileManager.default
        let folder = try? manager.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: destination, create: true)
        defer {
            if let folder {
                try? manager.removeItem(at: folder)
            }
        }
        let original = folder?.appendingPathComponent(destination.lastPathComponent)
        if let original {
            try? manager.copyItem(at: destination, to: original)
        }
        try Data(text.utf8).write(to: destination, options: .atomic)
        // Keep the Finder tags and comments.
        if let original, let mode = try? manager.attributesOfItem(atPath: destination.path)[.posixPermissions] as? Int {
            try? manager.setAttributes([.posixPermissions: mode | 0o200], ofItemAtPath: destination.path)
            copyfile(original.path, destination.path, nil, copyfile_flags_t(COPYFILE_XATTR))
            try? manager.setAttributes([.posixPermissions: mode], ofItemAtPath: destination.path)
        }
        inheritAccessRights(destination)
    }
    
    /// Give a file the access rights that its folder passes on to new files. A sandboxed atomic write leaves them out.
    private static func inheritAccessRights(_ file: URL) {
        if let present = acl_get_file(file.path, ACL_TYPE_EXTENDED) {
            acl_free(UnsafeMutableRawPointer(present))
            return
        }
        guard let rights = acl_get_file(file.deletingLastPathComponent().path, ACL_TYPE_EXTENDED) else {
            return
        }
        defer {
            acl_free(UnsafeMutableRawPointer(rights))
        }
        var excluded: [acl_entry_t] = []
        var count = 0
        var entry: acl_entry_t?
        var position = ACL_FIRST_ENTRY.rawValue
        while acl_get_entry(rights, position, &entry) == 0, let current = entry {
            position = ACL_NEXT_ENTRY.rawValue
            var flags: acl_flagset_t?
            var permissions: acl_permset_t?
            guard acl_get_flagset_np(UnsafeMutableRawPointer(current), &flags) == 0, acl_get_permset(current, &permissions) == 0,
                  acl_get_flag_np(flags, ACL_ENTRY_FILE_INHERIT) == 1 else {
                excluded.append(current)
                continue
            }
            count += 1
            acl_clear_flags_np(flags)
            acl_add_flag_np(flags, ACL_ENTRY_INHERITED)
            acl_delete_perm(permissions, ACL_DELETE_CHILD)
        }
        excluded.forEach { acl_delete_entry(rights, $0) }
        if count > 0 {
            acl_set_file(file.path, ACL_TYPE_EXTENDED, rights)
        }
    }
    
    /// `true` if the access rights of the file deny the writing, `false` if the sandbox does.
    private static func isPermissionDenied(_ error: CocoaError) -> Bool {
        return error.code == .fileWriteNoPermission && (error.underlying as? POSIXError)?.code == .EACCES
    }
    
    /// Ask before replacing a file that the user may not change, because its owner changes.
    private func confirmReplace(_ file: URL) -> NSApplication.ModalResponse {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = String(format: NSLocalizedString("You are not allowed to change “%@”. Do you want to replace it?", comment: "The argument is a file name"), file.lastPathComponent)
        alert.informativeText = NSLocalizedString("The new file will belong to you.", comment: "")
        alert.addButton(withTitle: NSLocalizedString("Replace", comment: "Replace button"))
        alert.addButton(withTitle: NSLocalizedString("Cancel", comment: "Cancel button")).keyEquivalent = "\u{1b}"
        alert.addButton(withTitle: NSLocalizedString("Save As…", comment: "Save as button"))
        return alert.runModal()
    }
    
    /// Ask before replacing a file changed by another application after the last loading.
    private func confirmOverwrite(_ file: URL) -> Bool {
        guard FileManager.default.fileExists(atPath: file.path), Self.readText(of: file) != savedText else {
            return true
        }
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = NSLocalizedString("The source markdown has been changed outside the app, do you want to replace it?", comment: "")
        alert.informativeText = NSLocalizedString("The changes made by the other application will be lost.", comment: "")
        alert.addButton(withTitle: NSLocalizedString("Replace", comment: "Replace button"))
        alert.addButton(withTitle: NSLocalizedString("Cancel", comment: "Cancel button")).keyEquivalent = "\u{1b}"
        return alert.runModal() == .alertFirstButtonReturn
    }
    
    /// The examples embedded in the application must not be changed.
    var isBundledDocument: Bool {
        guard let file = markdown_file else {
            return false
        }
        return file.standardizedFileURL.path.hasPrefix(Bundle.main.bundleURL.standardizedFileURL.path + "/")
    }
    
    /// Save the text of the editor to its file. Without a writable file asks where to save it.
    @IBAction func saveMarkdown(_ sender: Any) {
        saveMarkdown()
    }
    
    @discardableResult
    func saveMarkdown() -> Bool {
        if let file = markdown_file, savedText != nil, !isBundledDocument {
            guard confirmOverwrite(file) else {
                return false
            }
            let text = self.textView.string
            do {
                do {
                    try Self.write(text, to: file)
                } catch let error as CocoaError where Self.isPermissionDenied(error) {
                    switch confirmReplace(file) {
                    case .alertFirstButtonReturn:
                        try Self.replace(file, with: text)
                    case .alertSecondButtonReturn:
                        return false
                    default:
                        return saveMarkdownAs()
                    }
                }
                savedText = text
                edited = false
                startMonitorFile()
                return true
            } catch let error as CocoaError where error.code == .fileWriteNoPermission && !Self.isPermissionDenied(error) {
                // The sandbox grants the write access only to the files chosen by the user: ask for it.
                os_log("Unable to write %{private}@: %{public}@", log: OSLog.rendering, type: .info, file.path, error.localizedDescription)
            } catch {
                NSAlert(error: error).runModal()
                return false
            }
        }
        return saveMarkdownAs()
    }
    
    private func saveMarkdownAs() -> Bool {
        guard let dst = chooseMarkdownDestination(), exportCurrentMarkdown(to: dst) else {
            return false
        }
        // Continue with the saved file, without moving the text.
        let selection = textView.selectedRange()
        initialPosition = (editorScroll?.offset ?? 0, prev_scroll)
        markdown_file = dst
        textView.setSelectedRange(selection)
        return true
    }
    
    @IBAction func reloadMarkdown(_ sender: Any) {
        guard markdown_file != nil, confirmDiscardChanges() else {
            return
        }
        if !reloadIfChanged(force: edited) {
            doRefresh(sender)
        }
    }
    
    func startMonitorFile() {
        self.markdown_source?.cancel()
        self.markdown_source = nil
        
        guard let file = markdown_file else {
            return
        }
        
        let fileDescriptor = open(FileManager.default.fileSystemRepresentation(withPath: file.path), O_EVTONLY)
        guard fileDescriptor >= 0 else {
            return
        }
        
        let source = DispatchSource.makeFileSystemObjectSource(fileDescriptor: fileDescriptor, eventMask: .all, queue: DispatchQueue.main)
        source.setEventHandler { [weak self] in
            guard let me = self else {
                return
            }
            // Editors usually save by writing a temp file and renaming it over the
            // original, which replaces the inode this descriptor watches. Drop the
            // now-stale source and debounce the reload so the new file is in place
            // before reading it, then re-arm the watch on the new inode.
            me.markdown_source?.cancel()
            me.markdown_source = nil
            me.scheduleReloadFromDisk()
        }
        source.setCancelHandler {
            close(fileDescriptor)
        }
        self.markdown_source = source
        source.resume()
    }

    /// Reload the source file after an external change. Debounced and retried so the
    /// brief gap of an atomic save (rename over the original) is not mistaken for the
    /// file being deleted — which previously left the preview stuck on a load error.
    private func scheduleReloadFromDisk(retriesLeft: Int = 8) {
        self.pendingReload?.cancel()
        let work = DispatchWorkItem { [weak self] in
            guard let me = self, let file = me.markdown_file else {
                return
            }
            guard FileManager.default.fileExists(atPath: file.path) else {
                if retriesLeft > 0 {
                    me.scheduleReloadFromDisk(retriesLeft: retriesLeft - 1)
                }
                return
            }
            if me.edited {
                guard !me.isAskingToReload else {
                    return
                }
                // Watch the file before reading it, to not miss a change made in between.
                me.startMonitorFile()
                guard let text = Self.readText(of: file), text != me.savedText else {
                    return
                }
                let alert = NSAlert()
                alert.alertStyle = .warning
                alert.messageText = NSLocalizedString("The source markdown has been changed outside the app, do you want to reload it?", comment: "")
                alert.informativeText = NSLocalizedString("Changes made to the file will be lost.", comment: "")
                alert.addButton(withTitle: NSLocalizedString("Reload", comment: "Reload button"))
                alert.addButton(withTitle: NSLocalizedString("Cancel", comment: "Cancel button")).keyEquivalent = "\u{1b}"
                me.isAskingToReload = true
                let answer = alert.runModal()
                me.isAskingToReload = false
                if answer == .alertFirstButtonReturn {
                    me.reloadIfChanged(force: true)
                } else {
                    // Do not ask again for the same change, but the file can be changed again in the meantime.
                    me.savedText = text
                    me.scheduleReloadFromDisk()
                }
            } else {
                me.reloadIfChanged()
            }
        }
        self.pendingReload = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: work)
    }
    
    @IBAction func exportPreview(_ sender: Any) {
        let savePanel = NSSavePanel()
        savePanel.canCreateDirectories = true
        savePanel.showsTagField = false
        savePanel.allowedContentTypes = [.html]
        savePanel.isExtensionHidden = false
        savePanel.nameFieldStringValue = "markdown.html"
        savePanel.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.modalPanelWindow)))
        
        let result = savePanel.runModal()
        
        guard result.rawValue == NSApplication.ModalResponse.OK.rawValue, let dst = savePanel.url else {
            return
        }
        
        let body: String
        let settings = self.updateSettings()
        
        var appearanceForced = false
        if settings.appearance == .undefined {
            settings.appearance = self.appearanceButton.state == .off ? .light : .dark
            appearanceForced = true
        }
        defer {
            if appearanceForced {
                settings.appearance = .undefined
            }
        }
        
        do {
            body = try settings.render(text: self.textView.string, filename: markdown_file?.lastPathComponent ?? "", baseDir: markdown_file?.deletingLastPathComponent().path ?? "")
        } catch {
            body = "Error"
        }
        
        let html = settings.getCompleteHTML(title: markdown_file?.lastPathComponent ?? "markdown", body: body)
        do {
            try html.write(to: dst, atomically: true, encoding: .utf8)
        } catch {
            let alert = NSAlert()
            alert.alertStyle = .critical
            alert.messageText = NSLocalizedString("Unable to export the HTML preview!", comment: "")
            alert.addButton(withTitle: NSLocalizedString("Close", comment: "Close button")).keyEquivalent = "\u{1b}"
            alert.runModal()
        }
    }
    
    @IBAction func saveDocument(_ sender: Any) {
        saveAction(sender)
    }
    
    @IBAction func revertDocumentToSaved(_ sender: Any) {
        let settings = Settings.shared
        settings.initFromDefaults()
        self.initFromSettings(settings)
    }
    
    @IBAction func resetToFactory(_ sender: Any) {
        let alert = NSAlert()
        alert.messageText = NSLocalizedString("Are you sure to reset all settings to factory default?", comment: "")
        alert.addButton(withTitle: NSLocalizedString("Yes", comment: "Yes button")).keyEquivalent = "\r"
        alert.addButton(withTitle: NSLocalizedString("No", comment: "No button")).keyEquivalent = "\u{1b}"
        let r = alert.runModal()
        if r == .alertFirstButtonReturn {
            let settings = Settings.shared
            settings.resetToFactory()
            settings.save()
            self.initFromSettings(settings)
        }
    }
    
    @IBAction func checkForUpdates(_ sender: Any) {
        (NSApplication.shared.delegate as? AppDelegate)?.checkForUpdates(sender)
    }
    
    @IBAction func handleQLSizeChanged(_ sender: NSPopUpButton) {
        self.qlWindowSizeCustomized = sender.indexOfSelectedItem == 1
    }
    
    @IBAction func saveAction(_ sender: Any) {
        let settings = self.updateSettings(withAlert: true)
        
        let r = settings.save()
        if r {
            isDirty = false
        } else {
            print("Error saving settings")
            os_log(
                "Error saving settings",
                log: OSLog.quickLookExtension,
                type: .error
            )
            
            let panel = NSAlert()
            panel.messageText = NSLocalizedString("Error saving the settings!", comment: "")
            panel.alertStyle = .warning
            panel.addButton(withTitle: NSLocalizedString("Close", comment: "Close button")).keyEquivalent = "\u{1b}"
            panel.runModal()
        }
    }
    
    @IBAction func refresh(_ sender: Any) {
        self.doRefresh(sender)
    }

    @IBAction func doRefresh(_ sender: Any)  {
        pendingRefresh?.cancel()
        progressIndicator.startAnimation(self)
        renderPreview()
    }
    
    /// Update the preview shortly after the last change of the text.
    private func scheduleRefresh() {
        pendingRefresh?.cancel()
        guard autoRefresh else {
            return
        }
        let work = DispatchWorkItem { [weak self] in
            self?.renderPreview()
        }
        pendingRefresh = work
        // Documents that are slow to render must not slow down the typing.
        DispatchQueue.main.asyncAfter(deadline: .now() + max(0.25, 2 * lastRenderTime), execute: work)
    }
    
    private func renderPreview() {
        
        // self.webView.loadHTMLString("", baseURL: nil)
        // self.webView.isHidden = true
        
        let body: String
        let settings = self.updateSettings()

        var appearanceForced = false
        if settings.appearance == .undefined {
            settings.appearance = self.appearanceButton.state == .off ? .light : .dark
            appearanceForced = true
        }
        defer {
            if appearanceForced {
                settings.appearance = .undefined
            }
        }
        
        let startTime = CFAbsoluteTimeGetCurrent()
        
        do {
            body = try settings.render(text: self.textView.string, filename: self.markdown_file?.lastPathComponent ?? "", baseDir: markdown_file?.deletingLastPathComponent().path ?? "", sourcePositions: true)
        } catch {
            body = "Error"
        }
        
        let html = settings.getCompleteHTML(title: ".md", body: body)
        let timeElapsed = CFAbsoluteTimeGetCurrent() - startTime
        lastRenderTime = timeElapsed
        
        previewPage += 1
        let script = PreviewScrollScript.source(page: previewPage, scroll: prev_scroll, fragment: pendingFragment, lineCount: editorScroll?.lineCount ?? 1)
        pendingFragment = nil
        pendingPreviewLine = nil
        let controller = webView.configuration.userContentController
        controller.removeAllUserScripts()
        controller.addUserScript(WKUserScript(source: script, injectionTime: .atDocumentEnd, forMainFrameOnly: true, in: .defaultClient))
        previewLeftDocument = false
        webView.loadHTMLString(html, baseURL: markdown_file?.deletingLastPathComponent())
        updateHistoryButtons()
        
        let data = html.data(using: .utf8)
        
        elapsedTimeLabel = String.localizedStringWithFormat(NSLocalizedString("Rendered in %.3f seconds | %@", comment: ""), timeElapsed, self.byteFormatter.string(fromByteCount: Int64(data?.count ?? 0)))
    }
    
    // MARK: Scroll
    
    /// Show in the preview the line shown by the editor. While the preview is busy only the last line is retained.
    private func scrollPreview(toLine line: Double) {
        pendingPreviewLine = line
        guard !isScrollingPreview else {
            return
        }
        isScrollingPreview = true
        pendingPreviewLine = nil
        webView.evaluateJavaScript("window.qlmarkdownScrollToLine?.(\(line)); null", in: nil, in: .defaultClient) { [weak self] _ in
            guard let self else { return }
            self.isScrollingPreview = false
            if let line = self.pendingPreviewLine {
                self.scrollPreview(toLine: line)
            }
        }
    }
    
    private func showAnchor(_ name: String) {
        guard let data = try? JSONEncoder().encode(name), let argument = String(data: data, encoding: .utf8) else {
            return
        }
        webView.evaluateJavaScript("window.qlmarkdownShowAnchor?.(\(argument)); null", in: nil, in: .defaultClient, completionHandler: nil)
    }
    
    // MARK: History
    
    private var currentHistoryEntry: HistoryEntry? {
        return markdown_file.map { HistoryEntry(file: $0, previewScroll: prev_scroll, editorOffset: editorScroll?.offset ?? 0) }
    }
    
    var canGoBack: Bool {
        return previewLeftDocument || !backHistory.isEmpty
    }
    
    var canGoForward: Bool {
        return !forwardHistory.isEmpty
    }
    
    fileprivate func updateHistoryButtons() {
        (self.view.window?.windowController as? PreferencesWindowController)?.updateHistoryItem()
    }
    
    @IBAction func showPreviousDocument(_ sender: Any) {
        if previewLeftDocument {
            doRefresh(sender)
        } else {
            showHistoryEntry(from: \.backHistory, to: \.forwardHistory)
        }
    }
    
    @IBAction func showNextDocument(_ sender: Any) {
        showHistoryEntry(from: \.forwardHistory, to: \.backHistory)
    }
    
    private func showHistoryEntry(from source: ReferenceWritableKeyPath<ViewController, [HistoryEntry]>, to destination: ReferenceWritableKeyPath<ViewController, [HistoryEntry]>) {
        guard let entry = self[keyPath: source].last, let current = currentHistoryEntry, confirmDiscardChanges() else {
            return
        }
        self[keyPath: source].removeLast()
        self[keyPath: destination].append(current)
        initialPosition = (entry.editorOffset, entry.previewScroll)
        markdown_file = entry.file
    }
    
    // MARK: Find
    
    /// The editor uses its own find bar, the preview has a similar one.
    /// Search the preview, unless the user is working in the editor. A pane closed with the divider is never searched.
    @IBAction func performFindPanelAction(_ sender: Any) {
        let action = NSFindPanelAction(rawValue: UInt((sender as? NSMenuItem)?.tag ?? 1))
        if findsInPreview {
            switch action {
            case .showFindPanel:
                showFindBar()
                return
            case .next, .previous:
                if let findBar {
                    findBar.find(backwards: action == .previous)
                } else {
                    showFindBar()
                }
                return
            default:
                break
            }
        }
        view.window?.makeFirstResponder(textView)
        textView.performFindPanelAction(sender)
    }
    
    private var isPreviewFocused: Bool {
        return (view.window?.firstResponder as? NSView)?.isDescendant(of: webViewContainer) ?? false
    }
    
    fileprivate var findsInPreview: Bool {
        guard isPaneOpen(webViewContainer) else {
            return false
        }
        guard isPaneOpen(textView), let editor = textView.enclosingScrollView else {
            return true
        }
        return !((view.window?.firstResponder as? NSView)?.isDescendant(of: editor) ?? false)
    }
    
    /// `false` when the divider leaves no usable room for the pane of the view.
    private func isPaneOpen(_ view: NSView) -> Bool {
        var pane = view
        while let parent = pane.superview, !(parent is NSSplitView) {
            pane = parent
        }
        return !pane.isHidden && pane.frame.width >= 100
    }
    
    private func showFindBar() {
        if findBar == nil {
            let bar = PreviewFindBar(webView: webView) { [weak self] in
                self?.hideFindBar()
            }
            bar.translatesAutoresizingMaskIntoConstraints = false
            webViewContainer.addSubview(bar)
            webViewBottomConstraint?.isActive = false
            webViewBottomConstraint = webView.bottomAnchor.constraint(equalTo: bar.topAnchor)
            NSLayoutConstraint.activate([
                bar.bottomAnchor.constraint(equalTo: webViewContainer.bottomAnchor),
                bar.leadingAnchor.constraint(equalTo: webViewContainer.leadingAnchor),
                bar.trailingAnchor.constraint(equalTo: webViewContainer.trailingAnchor),
                webViewBottomConstraint!,
            ])
            findBar = bar
        }
        findBar?.focus()
    }
    
    private func hideFindBar() {
        view.window?.makeFirstResponder(webView)
        findBar?.removeFromSuperview()
        findBar = nil
        webViewBottomConstraint = webView.bottomAnchor.constraint(equalTo: webViewContainer.bottomAnchor)
        webViewBottomConstraint?.isActive = true
    }
    
    func rememberDivider() {
        var ancestor: NSView? = webViewContainer
        while let view = ancestor, !(view is NSSplitView) {
            ancestor = view.superview
        }
        guard let splitView = ancestor as? NSSplitView else {
            return
        }
        splitView.autosaveName = "PreferencesDivider"
        NotificationCenter.default.addObserver(self, selector: #selector(dividerDidMove(_:)), name: NSSplitView.didResizeSubviewsNotification, object: splitView)
    }
    
    /// A closed editor must not keep the keyboard focus, the typed text would go into it unseen.
    @objc private func dividerDidMove(_ notification: Notification) {
        if let editor = textView.enclosingScrollView, !isPaneOpen(editor),
           let responder = view.window?.firstResponder as? NSView, responder.isDescendant(of: editor) {
            view.window?.makeFirstResponder(webView)
        }
    }
    
    fileprivate func updateDocumentEdited() {
        self.view.window?.isDocumentEdited = isDirty || edited
    }
    
    func importStyle(copyOnSharedFolder: Bool) -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false
        panel.canCreateDirectories = false
        panel.allowsMultipleSelection = false
        if #available(macOS 15, *) {
            panel.allowedContentTypes = [.css]
        } else {
            panel.allowedContentTypes = [UTType(filenameExtension: "css") ?? .data]
        }
        panel.message = NSLocalizedString("Select a custom CSS style", comment: "")
        
        let result = panel.runModal()
        
        guard result.rawValue == NSApplication.ModalResponse.OK.rawValue, let src = panel.url else {
            return nil
        }
            
        if copyOnSharedFolder {
            return Settings.storeStyle(name: src.lastPathComponent, data: try? Data(contentsOf: src));
        } else {
            return src
        }
    }
    
    @IBAction func handleImportStyle(_ sender: NSPopUpButton) {
        if let url = importStyle(copyOnSharedFolder: true) {
            self.initStylesPopup(resetStyles: true)
            customCSSFile = url
        }
    }
    
    @IBAction func handleStypesPopup(_ sender: NSPopUpButton) {
        let tag = sender.selectedTag()
        switch tag {
        case -1, /* Browse */ -2 /* Import */:
            if let url = importStyle(copyOnSharedFolder: tag == -2) {
                self.initStylesPopup(resetStyles: true)
                customCSSFile = url
            } else {
                updateCustomCSSPopup()
            }
            
        case -4: // Open application support folder
            updateCustomCSSPopup()
            
            self.revealApplicationSupportInFinder(self)
        
        case -5: // Refresh list
            let css = self.customCSSFile
            self.pauseAutoRefresh += 1
            self.customCSSFile = nil
            self.initStylesPopup(resetStyles: true)
            self.customCSSFile = css
            self.pauseAutoRefresh -= 1
            
        case -6: // Reveal
            updateCustomCSSPopup()
            
            guard customCSSFile == nil || customCSSFile!.lastPathComponent != "-" else {
                return
            }
            
            if customCSSFile == nil {
                // Download default theme.
                let savePanel = NSSavePanel()
                savePanel.canCreateDirectories = true
                savePanel.showsTagField = false
                if #available(macOS 15, *) {
                    savePanel.allowedContentTypes = [.css]
                } else {
                    savePanel.allowedContentTypes = [UTType(filenameExtension: "css") ?? .data]
                }
                savePanel.isExtensionHidden = false
                savePanel.nameFieldStringValue = "default.css"
                savePanel.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.modalPanelWindow)))
                
                let result = savePanel.runModal()
                
                guard result.rawValue == NSApplication.ModalResponse.OK.rawValue, let dst = savePanel.url, let src = Bundle.main.url(forResource: "default", withExtension: "css") else {
                    return
                }
                do {
                    let css = try String(contentsOf: src, encoding: .utf8)
                    try css.write(to: dst, atomically: true, encoding: .utf8)
                } catch {
                    let alert = NSAlert()
                    alert.alertStyle = .critical
                    alert.messageText = NSLocalizedString("Unable to export the css style!", comment: "")
                    alert.addButton(withTitle: NSLocalizedString("Close", comment: "Close button")).keyEquivalent = "\u{1b}"
                    alert.runModal()
                }
            } else {
                // Reveal current theme.
                self.revealCSSInFinder(self)
            }
        case -100:
            // Default theme.
            customCSSFile = nil
        case -101:
            // None
            customCSSFile = URL(fileURLWithPath: "-")
            
        default:
            if let item = sender.selectedItem, item.tag >= 0 {
                let url: URL
                if item.tag == 1, let base = Settings.stylesFolder{
                    url = base.appendingPathComponent(item.title)
                } else {
                    url = URL(fileURLWithPath: item.title)
                }
                customCSSFile = url
            }
            updateCustomCSSPopup()
        }
    }
    
    @IBAction func revealCSSInFinder(_ sender: Any) {
        guard let url = self.customCSSFile else {
            return
        }
        NSWorkspace.shared.selectFile(url.path, inFileViewerRootedAtPath: "")
    }
    
    @IBAction func revealApplicationSupportInFinder(_ sender: Any) {
        if let url = Settings.stylesFolder{
            NSWorkspace.shared.selectFile(url.path, inFileViewerRootedAtPath: "")
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let configuration = WKWebViewConfiguration()
        configuration.preferences.setValue(true, forKey: "developerExtrasEnabled")
        configuration.userContentController.add(self, contentWorld: .defaultClient, name: PreviewScrollScript.messageName)
        
        self.webView = PreviewWebView(frame: self.webViewContainer.bounds, configuration: configuration)
        self.webView.navigationDelegate = self
        self.webView.translatesAutoresizingMaskIntoConstraints = false
        
        self.webViewContainer.addSubview(self.webView, positioned: .below, relativeTo: self.progressIndicator)
        
        let bottomConstraint = webView.bottomAnchor.constraint(equalTo: webViewContainer.bottomAnchor)
        webViewBottomConstraint = bottomConstraint
        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: webViewContainer.leadingAnchor),
            webView.topAnchor.constraint(equalTo: webViewContainer.topAnchor),
            webView.trailingAnchor.constraint(equalTo: webViewContainer.trailingAnchor),
            bottomConstraint
        ])
        
        // The text view does not notify its delegate of the changes made by undo and redo.
        for name in [Notification.Name.NSUndoManagerDidUndoChange, .NSUndoManagerDidRedoChange] {
            NotificationCenter.default.addObserver(self, selector: #selector(undoManagerDidChange(_:)), name: name, object: nil)
        }
        
        editorScroll = EditorScroll(textView: textView) { [weak self] line in
            self?.scrollPreview(toLine: line)
        }
        
        pauseAutoSave += 1
        
        if let path = Settings.shared.getHighlightSupportPath() {
            cmark_syntax_highlight_init("\(path)/".cString(using: .utf8))
        }
        
        self.textView.isAutomaticQuoteSubstitutionEnabled = false // Settings this option on interfacebuilder is ignored.
        self.textView.isAutomaticTextReplacementEnabled = false
        self.textView.isAutomaticDashSubstitutionEnabled = false
        textView.font = NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)
                
        self.appearanceButton.state = Settings.isLightAppearance ? .off : .on
        self.appearanceButton.toolTip = self.appearanceButton.state == .on ? NSLocalizedString("Switch to light appearance.", comment: "") : NSLocalizedString("Switch to dark appearance.", comment: "")
        
        let settings = Settings.shared
        
        // let settings = Settings.shared
        
        self.initFromSettings(settings)
        
        self.updateCustomCSSPopup()
        self.updateEmojiPopup()
        self.updateStrikethroughPopup()
        self.updateYamlPopup()
        self.updateMathPopup()
        self.updateMermaidPopup()
        markdown_file = Bundle.main.url(forResource: "test1", withExtension: "md", subdirectory: "examples")
        
        tabView.selectTabViewItem(at: 0)
        
        DispatchQueue.main.async {
            self.textView.setSelectedRange(NSRange(location: 0, length: 0))
        }
        
        isLoaded = true
        
        if baseFontSize <= 0 {
            baseFontSize = 12
        }
        
        doRefresh(self)
        
        isDirty = false
        pauseAutoSave -= 1
    }
    
    override func viewDidAppear() {
        super.viewDidAppear()
        
        guard firstView else {
            return
        }
        firstView = true;
        
        guard !UserDefaults.standard.bool(forKey: "qlmarkdown-suppress-editor-warning") else {
            return
        }
        
        let alert = NSAlert()
        
        alert.alertStyle = .warning
        alert.showsSuppressionButton = true
        alert.messageText = NSLocalizedString("QLMarkdown Preferences", comment: "")
        alert.informativeText = NSLocalizedString("This application is not intended to be a Markdown editor, but the interface for customising the Quick Look preview.", comment: "")
        alert.suppressionButton?.title = NSLocalizedString("Do not show this warning again", comment: "")
        
        alert.addButton(withTitle: NSLocalizedString("OK", comment: "OK button")).keyEquivalent = "\r"
        alert.runModal()
        
        if let suppressionButton = alert.suppressionButton, suppressionButton.state == .on {
            UserDefaults.standard.set(true, forKey: "qlmarkdown-suppress-editor-warning")
        }
    }
    
    
    @IBAction func doAutoRefresh(_ sender: NSMenuItem) {
        autoRefresh = !autoRefresh
        sender.state = autoRefresh ? .on : .off
    }
    
    override var representedObject: Any? {
        didSet {
        // Update the view, if already loaded.
        }
    }
    
    internal func getBundleContents(forResource: String, ofType: String) -> String?
    {
        if let p = Bundle.main.path(forResource: forResource, ofType: ofType), let data = FileManager.default.contents(atPath: p), let s = String(data: data, encoding: .utf8) {
            return s
        } else {
            return nil
        }
    }
    
    internal func initFromSettings(_ settings: Settings) {
        pauseAutoRefresh += 1
        pauseAutoSave += 1
        
        initStylesPopup()
        
        self.lockDirty = true
        
        self.debugMode = settings.debug
        self.isAboutVisible = settings.about
        self.renderAsCode = settings.renderAsCode
        
        self.qlWindowSizeCustomized = settings.qlWindowWidth ?? 0 > 0 && settings.qlWindowHeight ?? 0 > 0
        self.qlWindowWidth = Int(settings.qlWindowSize.width)
        self.qlWindowHeight = Int(settings.qlWindowSize.height)
        
        self.tableExtension = settings.tableExtension
        self.admonitionExtension = settings.admonitionExtension
        self.autoLinkExtension = settings.autoLinkExtension
        self.tagFilterExtension = settings.tagFilterExtension
        self.taskListExtension = settings.taskListExtension
        
        self.yamlExtension = settings.yamlExtension != .disabled
        self.yamlExtensionAll = settings.yamlExtension == .allFiles
        
        self.strikethroughExtension = settings.strikethroughExtension != .disabled
        self.strikethroughDoubleTildeOption = settings.strikethroughExtension == .double
        
        self.mathExtension = settings.mathExtension != .disabled
        self.mathExtensionEmbed = settings.mathExtension == .embed
        
        self.mermaidExtension = settings.mermaidExtension != .disabled
        self.mermaidExtensionEmbed = settings.mermaidExtension == .embed
        
        self.mentionExtension = settings.mentionExtension
        self.wikilinkExtension = settings.wikilinkExtension
        self.hashtagExtension = settings.hashtagExtension
        self.definitionListExtension = settings.definitionListExtension
        self.syntaxHighlightExtension = settings.syntaxHighlightExtension
        
        self.emojiExtension = settings.emojiExtension != .disabled
        self.emojiImageOption = settings.emojiExtension == .images
        
        self.headsExtension = settings.headsExtension
        self.highlightExtension = settings.highlightExtension
        self.inlineImageExtension = settings.inlineImageExtension
        self.subSuperScriptExtension = settings.supExtension
        self.alertExtension = settings.alertExtension
        
        self.hardBreakOption = settings.hardBreakOption
        self.noSoftBreakOption = settings.noSoftBreakOption
        self.unsafeHTMLOption = settings.unsafeHTMLOption
        self.validateUTFOption = settings.validateUTFOption
        self.smartQuotesOption = settings.smartQuotesOption
        self.tableOfContentsOption = settings.tableOfContentsOption
        self.footnotesOption = settings.footnotesOption
        
        self.customCSSFile = settings.customCSS
        self.customCSSOverride = settings.customCSSOverride
                
        self.syntaxLineNumbers = settings.syntaxLineNumbersOption
        self.syntaxWrapEnabled = settings.syntaxWordWrapOption > 0
        self.syntaxWrapCharacters = settings.syntaxWordWrapOption > 0 ? settings.syntaxWordWrapOption : 80
        self.syntaxTabsOption = settings.syntaxTabsOption
        
        self.isAboutVisible = settings.about
        
        appearancePopup.selectItem(withTag: settings.appearance.rawValue)
        
        isDirty = false
        pauseAutoRefresh -= 1
        pauseAutoSave -= 1
        self.lockDirty = false
        
        isValid = settings.checkValid()
        
        doRefresh(self)
    }
    
    /**
     * Update the settings based on the application UI.
     * - parameters:
     *  - withAlert: Show an alert if there are errors on the settings.
     */
    internal func updateSettings(withAlert: Bool = false) -> Settings {
        let settings = Settings.shared
        
        settings.appearance = Appearance(rawValue: self.appearancePopup.selectedTag()) ?? .undefined
        settings.debug = self.debugMode
        settings.renderAsCode = self.renderAsCode
        settings.qlWindowWidth = self.qlWindowSizeCustomized ? self.qlWindowWidth : nil
        settings.qlWindowHeight = self.qlWindowSizeCustomized ? self.qlWindowHeight : nil
        
        settings.tableExtension = self.tableExtension
        settings.admonitionExtension = self.admonitionExtension
        settings.autoLinkExtension = self.autoLinkExtension
        settings.tagFilterExtension = self.tagFilterExtension
        settings.taskListExtension = self.taskListExtension
        settings.yamlExtension = self.yamlExtension ? ( self.yamlExtensionAll ? .allFiles : .onlyRmd) : .disabled
        
        settings.mathExtension = self.mathExtension ? (self.mathExtensionEmbed ? .embed : .link) : .disabled
        settings.mermaidExtension = self.mermaidExtension ? (self.mermaidExtensionEmbed ? .embed : .link) : .disabled
        settings.mentionExtension = self.mentionExtension
        settings.wikilinkExtension = self.wikilinkExtension
        settings.hashtagExtension = self.hashtagExtension
        settings.definitionListExtension = self.definitionListExtension

        settings.emojiExtension = self.emojiExtension ? (self.emojiImageOption ? .images : .font) : .disabled
        
        settings.headsExtension = self.headsExtension
        settings.highlightExtension = self.highlightExtension
        settings.inlineImageExtension = self.inlineImageExtension
        settings.subExtension = self.subSuperScriptExtension
        settings.supExtension = self.subSuperScriptExtension
        settings.alertExtension = self.alertExtension
        
        settings.strikethroughExtension = self.strikethroughExtension ? (self.strikethroughDoubleTildeOption ? .double : .single) : .disabled
        
        settings.syntaxHighlightExtension = self.syntaxHighlightExtension
        settings.syntaxLineNumbersOption = self.syntaxLineNumbers
        settings.syntaxWordWrapOption = self.syntaxWrapEnabled ? self.syntaxWrapCharacters : 0
        settings.syntaxTabsOption = self.syntaxTabsOption
        
        settings.hardBreakOption = self.hardBreakOption
        settings.noSoftBreakOption = self.noSoftBreakOption
        settings.unsafeHTMLOption = self.unsafeHTMLOption
        settings.validateUTFOption = self.validateUTFOption
        settings.smartQuotesOption = self.smartQuotesOption
        settings.tableOfContentsOption = self.tableOfContentsOption
        settings.footnotesOption = self.footnotesOption
        
        settings.baseFontSize = self.useBaseFontSize ? self.baseFontSize : 0
        settings.customCSSOverride = self.customCSSOverride
        settings.customCSS = self.customCSSFile
        
        settings.about = self.isAboutVisible
        
        if !settings.checkValid() && withAlert {
            showAlertInfo(settings: settings)
        }
        
        return settings
    }
    
    @IBAction func showAlertInfo(_ sender: Any) {
        showAlertInfo()
    }
    
    func showAlertInfo(settings: Settings? = nil) {
        let settings = settings ?? updateSettings(withAlert: false)
        
        var msg: [String] = []
        let valid = settings.checkValid(messages: &msg)
        
        let alert = NSAlert()
        if valid {
            alert.messageText = NSLocalizedString("Configuration settings valid", comment: "popup alert title")
            alert.alertStyle = .informational
        } else {
            alert.messageText = NSLocalizedString("Configuration settings errors!", comment: "popup alert title")
            alert.alertStyle = .warning
        }
        
        if !msg.isEmpty {
            alert.informativeText = " - " + msg.joined(separator: "\n - ")
        }
        
        alert.addButton(withTitle: NSLocalizedString("Close", comment: "Close button")).keyEquivalent = "\u{1b}"
        alert.runModal()
    }
    
    
    @IBAction func resetDependencyLibraries(_ sender: Any) {
        Settings.shared.installDependencies(override: .always)
    }
    
    @IBAction func openSystemSettings(_ sender: Any) {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.ExtensionsPreferences?extensionPointIdentifier=com.apple.quicklook.preview")!)
    }

}

// MARK: - NSMenuItemValidation
extension ViewController: NSMenuItemValidation {
    /**
     * Update the state of a menu item inside the context menu of a javascript library extension.
     * - Returns: `true` if the menu item must be enabled.
     */
    private static func updateJSExtensionEmbedMenuItem(_ menu: NSMenuItem, state: Bool, fileUrl: URL?, byteFormatter: ByteCountFormatter) -> Bool {
        menu.state = state ? .on : .off
        menu.toolTip = fileUrl?.path ?? ""
        if let url = fileUrl, url.isFileURL && FileManager.default.fileExists(atPath: url.path) {
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
            menu.title = String.localizedStringWithFormat(NSLocalizedString("Embed (%@)", comment: ""), byteFormatter.string(fromByteCount: Int64(size)))
            return true
        } else {
            menu.title = NSLocalizedString("Embed (file missing)", comment: "")
            return false
        }
    }
    
    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool
    {
        if menuItem.identifier?.rawValue == "auto refresh" {
            menuItem.state = autoRefresh ? .on : .off
        } else if menuItem.action == #selector(self.saveDocument(_:)) || menuItem.action == #selector(self.saveAction(_:)) {
            return self.isDirty
        } else if menuItem.action == #selector(self.revertDocumentToSaved(_:)) {
            return self.isDirty
        } else if menuItem.action == #selector(self.saveMarkdown(_:)) {
            return self.edited
        } else if menuItem.action == #selector(self.performFindPanelAction(_:)), isPreviewFocused || !isPaneOpen(textView) {
            // The preview can only search.
            return [.showFindPanel, .next, .previous].contains(NSFindPanelAction(rawValue: UInt(menuItem.tag)))
        } else if menuItem.action == #selector(self.showPreviousDocument(_:)) {
            return self.canGoBack
        } else if menuItem.action == #selector(self.showNextDocument(_:)) {
            return self.canGoForward
        } else {
            switch menuItem.identifier?.rawValue {
            case "mnu_emoji":
                menuItem.isEnabled = false
                return false
            case "mnu_emoji_font":
                menuItem.state = self.emojiExtension && !self.emojiImageOption ? .on : .off
            case "mnu_emoji_image":
                menuItem.state = self.emojiExtension && self.emojiImageOption ? .on : .off
            case "mnu_emoji_off":
                menuItem.state = self.emojiExtension ? .off : .on
            
            case "mnu_math":
                menuItem.title = String.localizedStringWithFormat(NSLocalizedString("Math library %@", comment: "Math library menu title"), Settings.mathJaxVersion)
                return false
            case "mnu_math_link":
                menuItem.state = mathExtension && !mathExtensionEmbed ? .on : .off
            case "mnu_math_embed":
                return Self.updateJSExtensionEmbedMenuItem(menuItem, state: mathExtension && mathExtensionEmbed, fileUrl: Settings.shared.mathJaxFileUrl, byteFormatter: byteFormatter)
            case "mnu_math_disabled":
                menuItem.state = mathExtension ? .off : .on
                
            case "mnu_mermaid":
                menuItem.title = String.localizedStringWithFormat(NSLocalizedString("Mermaid library %@", comment: "Mermaid library menu title"), Settings.mermaidVersion)
                return false
            case "mnu_mermaid_link":
                menuItem.state = mermaidExtension && !mermaidExtensionEmbed ? .on : .off
            case "mnu_mermaid_embed":
                return Self.updateJSExtensionEmbedMenuItem(menuItem, state: mermaidExtension && mermaidExtensionEmbed, fileUrl: Settings.shared.mermaidFileUrl, byteFormatter: byteFormatter)
            case "mnu_mermaid_disabled":
                menuItem.state = mermaidExtension ? .off : .on
                
            case "mnu_yaml":
                return false
            case "mnu_yaml_rmd":
                menuItem.state = self.yamlExtension && !self.yamlExtensionAll ? .on : .off
            case "mnu_yaml_all":
                menuItem.state = self.yamlExtension && self.yamlExtensionAll ? .on : .off
            case "mnu_yaml_disabled":
                menuItem.state = self.yamlExtension ? .off : .on
            
            case "mnu_strikethrough":
                return false
            case "mnu_strikethrough_1":
                menuItem.state = self.strikethroughExtension && !self.strikethroughDoubleTildeOption ? .on : .off
            case "mnu_strikethrough_2":
                menuItem.state = self.strikethroughExtension && self.strikethroughDoubleTildeOption ? .on : .off
            case "mnu_strikethrough_0":
                menuItem.state = self.strikethroughExtension ? .off : .on
            
            case "mnu_highlight":
                return false
            case "mnu_highlight_on":
                menuItem.state = self.syntaxHighlightExtension ? .on : .off
            case "mnu_highlight_ln":
                menuItem.state = self.syntaxLineNumbers ? .on : .off
                return self.syntaxHighlightExtension
            case "mnu_highlight_tab_0", "mnu_highlight_tab_2", "mnu_highlight_tab_4", "mnu_highlight_tab_8":
                menuItem.state = self.syntaxTabsOption == menuItem.tag ? .on : .off
                return self.syntaxHighlightExtension
            case "mnu_highlight_ww_0":
                menuItem.state = !self.syntaxWrapEnabled ? .on : .off
                return self.syntaxHighlightExtension
            case "mnu_highlight_ww_80", "mnu_highlight_ww_120", "mnu_highlight_ww_custom":
                menuItem.state = self.syntaxWrapEnabled && self.syntaxWrapCharacters == menuItem.tag ? .on : .off
                return self.syntaxHighlightExtension
            case "mnu_highlight_tab", "mnu_highlight_ww", "mnu_highlight_ww_x":
                return self.syntaxHighlightExtension
            case "mnu_highlight_off":
                menuItem.state = !self.syntaxHighlightExtension ? .on : .off
            default:
                break
            }
        }
        
        return true
    }
}

// MARK: - WKNavigationDelegate
extension ViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        // The rendered document has the URL of its folder.
        previewLeftDocument = webView.url?.isFileURL == true && webView.url?.path != markdown_file?.deletingLastPathComponent().path
        if previewLeftDocument {
            // Ignore the scroll of the other file.
            previewPage += 1
        }
        updateHistoryButtons()
    }
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        progressIndicator.stopAnimation(self)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print(error)
        // self.webView.isHidden = false
        progressIndicator.stopAnimation(self)
    }
    
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if navigationAction.navigationType == .linkActivated, let url = navigationAction.request.url, let file = Self.markdownDocument(for: url) {
            decisionHandler(.cancel)
            // Leave the callback before asking to discard the changes.
            DispatchQueue.main.async {
                self.openMarkdown(file: file, history: true, fragment: url.fragment?.removingPercentEncoding)
            }
            return
        }
        if navigationAction.navigationType == .linkActivated, let url = navigationAction.request.url, url.scheme != "file" {
            // The document is untrusted, and WebKit reports a script-synthesized click as
            // .linkActivated too, so a link activation is not proof of a user gesture. Hand only
            // allowlisted schemes straight to the system and confirm anything else.
            if Settings.isExternalSchemeAllowed(url) {
                if NSWorkspace.shared.open(url) {
                    decisionHandler(.cancel)
                    return
                }
            } else if Self.confirmOpenExternalURL(url) {
                NSWorkspace.shared.open(url)
            }
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }
    
    /// Ask before letting a previewed document open a non-allowlisted scheme in another app.
    static func confirmOpenExternalURL(_ url: URL) -> Bool {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = NSLocalizedString("Open this link in another application?", comment: "")
        alert.informativeText = url.absoluteString
        alert.addButton(withTitle: NSLocalizedString("Open", comment: ""))
        alert.addButton(withTitle: NSLocalizedString("Cancel", comment: ""))
        return alert.runModal() == .alertFirstButtonReturn
    }
}

// MARK: - WKScriptMessageHandler
extension ViewController: WKScriptMessageHandler {
    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == PreviewScrollScript.messageName, let dict = message.body as? [String : Any],
              dict["page"] as? Int == previewPage, let p = dict["scroll"] as? Double else {
            return
        }
        self.prev_scroll = p
        if let line = dict["line"] as? Double {
            editorScroll?.scroll(toLine: line)
        }
    }
}

// MARK: - PreferencesWindowController
extension NSToolbarItem.Identifier {
    static let history = NSToolbarItem.Identifier("history")
    static let coffee = NSToolbarItem.Identifier("coffee")
}

class PreferencesWindowController: NSWindowController, NSWindowDelegate, NSToolbarDelegate {
    var askToSave = true
    
    override func windowDidLoad() {
        super.windowDidLoad()
        
        // Localize the window title and subtitle
        // self.window?.title = NSLocalizedString("main_window_title", comment: "Title for the main application window")
        updateSubtitle()
        
        // Remember the size and the position of the window and of the divider.
        self.shouldCascadeWindows = false
        self.windowFrameAutosaveName = "PreferencesWindow"
        (self.contentViewController as? ViewController)?.rememberDivider()
        
        addToolbar()
    }
    
    // MARK: Toolbar
    
    /// The toolbar is not in the storyboard, because there its items can still be missing in `windowDidLoad`.
    private func addToolbar() {
        let toolbar = NSToolbar(identifier: "PreferencesWindow")
        toolbar.delegate = self
        toolbar.displayMode = .iconAndLabel
        toolbar.allowsUserCustomization = false
        self.window?.toolbar = toolbar
    }
    
    func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        return [.history, .flexibleSpace, .coffee]
    }
    
    func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        return toolbarDefaultItemIdentifiers(toolbar)
    }
    
    private lazy var historyItem: NSToolbarItemGroup = {
        let titles = [
            NSLocalizedString("Back", comment: "Return to the previous document"),
            NSLocalizedString("Forward", comment: "Return to the next document"),
        ]
        let images = zip(["chevron.left", "chevron.right"], titles).map {
            NSImage(systemSymbolName: $0, accessibilityDescription: $1)!
        }
        let group = NSToolbarItemGroup(itemIdentifier: .history, images: images, selectionMode: .momentary, labels: titles, target: self, action: #selector(showHistory(_:)))
        group.isNavigational = true
        group.autovalidates = false
        for (item, title) in zip(group.subitems, titles) {
            item.toolTip = title
            item.autovalidates = false
        }
        return group
    }()
    
    func toolbar(_ toolbar: NSToolbar, itemForItemIdentifier identifier: NSToolbarItem.Identifier, willBeInsertedIntoToolbar flag: Bool) -> NSToolbarItem? {
        switch identifier {
        case .history:
            updateHistoryItem()
            return historyItem
        case .coffee:
            let item = NSToolbarItem(itemIdentifier: identifier)
            item.label = NSLocalizedString("Buy me a coffee", comment: "Toolbar button")
            item.paletteLabel = item.label
            item.image = NSImage(systemSymbolName: "cup.and.saucer", accessibilityDescription: item.label)
            item.action = #selector(AppDelegate.buyMeACoffee(_:))
            return item
        default:
            return nil
        }
    }
    
    func updateHistoryItem() {
        let controller = self.contentViewController as? ViewController
        historyItem.subitems[0].isEnabled = controller?.canGoBack ?? false
        historyItem.subitems[1].isEnabled = controller?.canGoForward ?? false
    }
    
    @objc private func showHistory(_ sender: NSToolbarItemGroup) {
        let controller = self.contentViewController as? ViewController
        if sender.selectedIndex == 0 {
            controller?.showPreviousDocument(sender)
        } else {
            controller?.showNextDocument(sender)
        }
    }
    
    /// Show the name of the opened document.
    func updateSubtitle() {
        let title = NSLocalizedString("Preferences", comment: "Subtitle showing current project state")
        if let controller = self.contentViewController as? ViewController, let file = controller.markdown_file, !controller.isBundledDocument {
            self.window?.subtitle = "\(title) – \(file.lastPathComponent)"
        } else {
            self.window?.subtitle = title
        }
    }
    
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard let contentViewController = self.contentViewController as? ViewController else {
            return true
        }
        if self.askToSave && contentViewController.isDirty {
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = NSLocalizedString("There are some modified settings", comment: "")
            alert.informativeText = NSLocalizedString("Do you want to save them before closing?", comment: "")
            alert.addButton(withTitle: NSLocalizedString("Save", comment: "Save button")).keyEquivalent = "\r"
            alert.addButton(withTitle: NSLocalizedString("Ignore", comment: "Ignore button")).keyEquivalent = "d"
            alert.addButton(withTitle: NSLocalizedString("Cancel", comment: "Cancel button")).keyEquivalent = "\u{1b}"
            
            let r = alert.runModal()
            switch r {
            case .OK, .alertFirstButtonReturn:
                // Save the settings
                contentViewController.saveAction(contentViewController);
            case .cancel, .alertThirdButtonReturn: // Cancel
                // Do not close the window
                return false
            default:
                break
            }
        }
        
        if contentViewController.edited, contentViewController.markdown_file != nil, !contentViewController.isBundledDocument {
            let alert = NSAlert()
            alert.alertStyle = .warning
            alert.messageText = NSLocalizedString("The markdown file is changed!", comment: "")
            alert.informativeText = NSLocalizedString("Do you want to save them before closing?", comment: "")
            alert.addButton(withTitle: NSLocalizedString("Save", comment: "Save button")).keyEquivalent = "\r"
            alert.addButton(withTitle: NSLocalizedString("Do not Save", comment: "Do not save button")).keyEquivalent = "d"
            alert.addButton(withTitle: NSLocalizedString("Cancel", comment: "Cancel button")).keyEquivalent = "\u{1b}"
            
            let r = alert.runModal()
            switch r {
            case .OK, .alertFirstButtonReturn:
                // Save the markdown file
                return contentViewController.saveMarkdown()
            case .cancel, .alertThirdButtonReturn: // Cancel
                // Do not close the window
                return false
            default:
                contentViewController.edited = false
                return true
            }
        }
        return true
    }
}


extension ViewController: NSMenuDelegate {
    func menuNeedsUpdate(_ menu: NSMenu) {
        if menu.identifier?.rawValue == "mnu_highlight_ww" || menu.identifier?.rawValue == "mnu_highlight_ww_submenu" {
            if menu.items.first(where: {$0.tag == self.syntaxWrapCharacters}) == nil {
                let item = NSMenuItem(title: String.localizedStringWithFormat(NSLocalizedString("%d characters", comment: ""), syntaxWrapCharacters), action: #selector(self.handleSyntaxHighlightMenu(_:)), keyEquivalent: "")
                item.identifier = NSUserInterfaceItemIdentifier("mnu_highlight_ww_custom")
                item.tag = syntaxWrapCharacters
                
                if let index = menu.items.firstIndex(where: { $0.tag > self.syntaxWrapCharacters}) {
                    menu.insertItem(item, at: index)
                } else {
                    menu.insertItem(item, at: menu.items.count - 1)
                }
            }
            return
        }
        
        if let item = menu.item(withTag: -6) {
            item.title = self.customCSSFile == nil ? NSLocalizedString("Download default CSS theme", comment: "") : NSLocalizedString("Reveal CSS in Finder", comment: "")
        }
        
        // print("menuNeedsUpdate")
    }
}

// MARK: - DropableTextView
/// Web view of the preview.
class PreviewWebView: WKWebView {
    /// A focused web view hands a shortcut to its page first and passes it on after the answer.
    /// A busy page would delay the menu commands, so offer the shortcut to the menu before.
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.modifierFlags.contains(.command),
           let responder = window?.firstResponder as? NSView, responder.isDescendant(of: self),
           NSApp.mainMenu?.performKeyEquivalent(with: event) == true {
            return true
        }
        return super.performKeyEquivalent(with: event)
    }
}

class DropableTextView: NSTextView {
    @IBOutlet weak var container: ViewController?
    
    override func performFindPanelAction(_ sender: Any?) {
        if let container, container.findsInPreview {
            container.performFindPanelAction(sender ?? self)
        } else {
            super.performFindPanelAction(sender)
        }
    }
    
    func endDrag(_ sender: NSDraggingInfo) {
        /*
        if let fileUrl = sender.draggingPasteboard.pasteboardItems?.first?.propertyList(forType: .fileURL) as? String, let url = URL(string: fileUrl) {
            
            // print(url.path)
        } else {
            print("fail")
        }*/
    }
    
    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        registerForDraggedTypes([.fileURL])
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        registerForDraggedTypes([.fileURL])
    }
    
    func checkFileDrop(_ sender: NSDraggingInfo) -> Bool {
        guard let board = sender.draggingPasteboard.propertyList(forType: NSPasteboard.PasteboardType(rawValue: "NSFilenamesPboardType")) as? NSArray,
              let path = board[0] as? String else {
            return false
        }
        let suffix = URL(fileURLWithPath: path).pathExtension.lowercased()
        if suffix == "md" || suffix == "markdown" || suffix == "rmd" || suffix == "qmd" {
            return true
        } else {
            return false
        }
    }
    
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        return checkFileDrop(sender) ? .copy : NSDragOperation()
    }
    
    override func prepareForDragOperation(_ sender: NSDraggingInfo) -> Bool {
        return checkFileDrop(sender)
    }
    
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        guard let board = sender.draggingPasteboard.propertyList(forType: NSPasteboard.PasteboardType(rawValue: "NSFilenamesPboardType")) as? NSArray,
              let path = board[0] as? String else {
            return false
        }
        
        let url = URL(fileURLWithPath: path)
        container?.openMarkdown(file: url)
        return true
        /*
        do {
            let s = try String(contentsOf: url, encoding: .utf8)
            self.string = s
            return true
        } catch {
            return false
        }
         */
    }
}

// MARK: - NSTextDelegate
extension ViewController: NSTextDelegate {
    func textDidChange(_ notification: Notification) {
        guard let sender = notification.object as? NSTextView, sender == textView else {
            return
        }
        textChanged()
    }
    
    @objc fileprivate func undoManagerDidChange(_ notification: Notification) {
        if let manager = textView.undoManager, notification.object as? UndoManager === manager {
            textChanged()
        }
    }
    
    private func textChanged() {
        editorScroll?.textDidChange()
        edited = textView.string != savedText
        scheduleRefresh()
    }
}
