import AppKit

@MainActor
class SettingsViewController: NSViewController {
    private var urlField: NSTextField!
    private var widthSlider: NSSlider!
    private var widthLabel: NSTextField!
    private var heightSlider: NSSlider!
    private var heightLabel: NSTextField!
    private var hideHeaderCheck: NSButton!
    private var headerHeightField: NSTextField!
    private var marginTopSlider: NSSlider!
    private var marginTopLabel: NSTextField!
    private var marginBottomSlider: NSSlider!
    private var marginBottomLabel: NSTextField!
    private var launchAtLoginCheck: NSButton!

    var onLiveUpdate: (() -> Void)?
    var onSave: (() -> Void)?

    override func loadView() {
        view = NSView(frame: NSRect(x: 0, y: 0, width: 320, height: 440))
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        preferredContentSize = NSSize(width: 320, height: 440)
        setupUI()
        loadSettings()
    }

    private func setupUI() {
        var y: CGFloat = 405

        // Title
        let titleLabel = makeLabel("Options", bold: true, size: 16)
        titleLabel.frame = NSRect(x: 20, y: y, width: 280, height: 24)
        view.addSubview(titleLabel)
        y -= 32

        // URL
        let urlLabel = makeLabel("URL", bold: true, size: 13)
        urlLabel.frame = NSRect(x: 20, y: y, width: 280, height: 18)
        view.addSubview(urlLabel)
        y -= 27

        urlField = NSTextField(frame: NSRect(x: 20, y: y, width: 280, height: 24))
        urlField.font = NSFont.systemFont(ofSize: 12)
        urlField.placeholderString = "http://homeassistant.local:8123/..."
        view.addSubview(urlField)
        y -= 32

        // Height / Width
        let heightTitle = makeLabel("Height", bold: true, size: 13)
        heightTitle.frame = NSRect(x: 20, y: y, width: 130, height: 18)
        view.addSubview(heightTitle)

        let widthTitle = makeLabel("Width", bold: true, size: 13)
        widthTitle.frame = NSRect(x: 170, y: y, width: 130, height: 18)
        view.addSubview(widthTitle)
        y -= 25

        heightSlider = NSSlider(value: 600, minValue: 100, maxValue: 1000, target: self, action: #selector(liveChanged))
        heightSlider.frame = NSRect(x: 20, y: y, width: 100, height: 20)
        view.addSubview(heightSlider)

        heightLabel = makeLabel("600", bold: false, size: 11)
        heightLabel.frame = NSRect(x: 122, y: y, width: 36, height: 18)
        view.addSubview(heightLabel)

        widthSlider = NSSlider(value: 380, minValue: 100, maxValue: 800, target: self, action: #selector(liveChanged))
        widthSlider.frame = NSRect(x: 170, y: y, width: 100, height: 20)
        view.addSubview(widthSlider)

        widthLabel = makeLabel("380", bold: false, size: 11)
        widthLabel.frame = NSRect(x: 272, y: y, width: 36, height: 18)
        view.addSubview(widthLabel)
        y -= 32

        // Header visibility / Header height
        let headerVisLabel = makeLabel("Header visibility", bold: true, size: 13)
        headerVisLabel.frame = NSRect(x: 20, y: y, width: 130, height: 18)
        view.addSubview(headerVisLabel)

        let headerHeightTitle = makeLabel("Header height", bold: true, size: 13)
        headerHeightTitle.frame = NSRect(x: 170, y: y, width: 130, height: 18)
        view.addSubview(headerHeightTitle)
        y -= 25

        hideHeaderCheck = NSButton(checkboxWithTitle: "Hide header", target: self, action: #selector(liveChanged))
        hideHeaderCheck.frame = NSRect(x: 20, y: y, width: 130, height: 20)
        view.addSubview(hideHeaderCheck)

        headerHeightField = NSTextField(frame: NSRect(x: 170, y: y, width: 80, height: 24))
        headerHeightField.font = NSFont.systemFont(ofSize: 12)
        headerHeightField.placeholderString = "58"
        view.addSubview(headerHeightField)
        y -= 36

        // Margins
        let marginTopTitle = makeLabel("Margin Top", bold: true, size: 13)
        marginTopTitle.frame = NSRect(x: 20, y: y, width: 130, height: 18)
        view.addSubview(marginTopTitle)

        let marginBottomTitle = makeLabel("Margin Bottom", bold: true, size: 13)
        marginBottomTitle.frame = NSRect(x: 170, y: y, width: 130, height: 18)
        view.addSubview(marginBottomTitle)
        y -= 25

        marginTopSlider = NSSlider(value: 0, minValue: -100, maxValue: 100, target: self, action: #selector(liveChanged))
        marginTopSlider.frame = NSRect(x: 20, y: y, width: 100, height: 20)
        view.addSubview(marginTopSlider)

        marginTopLabel = makeLabel("0", bold: false, size: 11)
        marginTopLabel.frame = NSRect(x: 122, y: y, width: 36, height: 18)
        view.addSubview(marginTopLabel)

        marginBottomSlider = NSSlider(value: 0, minValue: -100, maxValue: 100, target: self, action: #selector(liveChanged))
        marginBottomSlider.frame = NSRect(x: 170, y: y, width: 100, height: 20)
        view.addSubview(marginBottomSlider)

        marginBottomLabel = makeLabel("0", bold: false, size: 11)
        marginBottomLabel.frame = NSRect(x: 272, y: y, width: 36, height: 18)
        view.addSubview(marginBottomLabel)
        y -= 32

        // Launch at login
        launchAtLoginCheck = NSButton(checkboxWithTitle: "Iniciar com o Mac", target: nil, action: nil)
        launchAtLoginCheck.frame = NSRect(x: 20, y: y, width: 280, height: 20)
        view.addSubview(launchAtLoginCheck)
        y -= 36

        // Save button
        let saveButton = NSButton(frame: NSRect(x: 20, y: y, width: 280, height: 36))
        saveButton.title = "Save"
        saveButton.bezelStyle = .rounded
        saveButton.contentTintColor = NSColor.systemGreen
        saveButton.font = NSFont.boldSystemFont(ofSize: 14)
        saveButton.target = self
        saveButton.action = #selector(saveSettings)
        view.addSubview(saveButton)
    }

    private func loadSettings() {
        urlField.stringValue = Settings.url
        widthSlider.doubleValue = Double(Settings.width)
        heightSlider.doubleValue = Double(Settings.height)
        widthLabel.stringValue = "\(Int(Settings.width))"
        heightLabel.stringValue = "\(Int(Settings.height))"
        hideHeaderCheck.state = Settings.hideHeader ? .on : .off
        headerHeightField.stringValue = "\(Int(Settings.headerHeight))"
        marginTopSlider.doubleValue = Double(Settings.marginTop)
        marginBottomSlider.doubleValue = Double(Settings.marginBottom)
        marginTopLabel.stringValue = "\(Int(Settings.marginTop))"
        marginBottomLabel.stringValue = "\(Int(Settings.marginBottom))"
        launchAtLoginCheck.state = Settings.launchAtLogin ? .on : .off
    }

    @objc private func liveChanged(_ sender: Any?) {
        // Update labels
        widthLabel.stringValue = "\(Int(widthSlider.doubleValue))"
        heightLabel.stringValue = "\(Int(heightSlider.doubleValue))"
        marginTopLabel.stringValue = "\(Int(marginTopSlider.doubleValue))"
        marginBottomLabel.stringValue = "\(Int(marginBottomSlider.doubleValue))"

        // Apply to Settings immediately for live preview
        Settings.width = CGFloat(widthSlider.doubleValue)
        Settings.height = CGFloat(heightSlider.doubleValue)
        Settings.hideHeader = hideHeaderCheck.state == .on
        Settings.headerHeight = CGFloat(Int(headerHeightField.stringValue) ?? 58)
        Settings.marginTop = CGFloat(marginTopSlider.doubleValue)
        Settings.marginBottom = CGFloat(marginBottomSlider.doubleValue)

        onLiveUpdate?()
    }

    @objc private func saveSettings() {
        Settings.url = urlField.stringValue
        Settings.width = CGFloat(widthSlider.doubleValue)
        Settings.height = CGFloat(heightSlider.doubleValue)
        Settings.hideHeader = hideHeaderCheck.state == .on
        Settings.headerHeight = CGFloat(Int(headerHeightField.stringValue) ?? 58)
        Settings.marginTop = CGFloat(marginTopSlider.doubleValue)
        Settings.marginBottom = CGFloat(marginBottomSlider.doubleValue)
        Settings.launchAtLogin = launchAtLoginCheck.state == .on
        onSave?()
    }

    private func makeLabel(_ text: String, bold: Bool, size: CGFloat) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = bold ? NSFont.boldSystemFont(ofSize: size) : NSFont.systemFont(ofSize: size)
        label.isEditable = false
        label.isBordered = false
        label.backgroundColor = .clear
        return label
    }
}
