import Foundation
import ServiceManagement

@MainActor
struct Settings {
    private static let defaults = UserDefaults.standard

    private enum Key: String {
        case url = "ha_url"
        case width = "popup_width"
        case height = "popup_height"
        case hideHeader = "hide_header"
        case headerHeight = "header_height"
        case marginTop = "margin_top"
        case marginBottom = "margin_bottom"
    }

    static var url: String {
        get { defaults.string(forKey: Key.url.rawValue) ?? "http://homeassistant.local:8123/lovelace/default_view" }
        set { defaults.set(newValue, forKey: Key.url.rawValue) }
    }

    static var width: CGFloat {
        get {
            let v = defaults.double(forKey: Key.width.rawValue)
            return v > 0 ? v : 380
        }
        set { defaults.set(newValue, forKey: Key.width.rawValue) }
    }

    static var height: CGFloat {
        get {
            let v = defaults.double(forKey: Key.height.rawValue)
            return v > 0 ? v : 600
        }
        set { defaults.set(newValue, forKey: Key.height.rawValue) }
    }

    static var hideHeader: Bool {
        get { defaults.bool(forKey: Key.hideHeader.rawValue) }
        set { defaults.set(newValue, forKey: Key.hideHeader.rawValue) }
    }

    static var headerHeight: CGFloat {
        get {
            let v = defaults.double(forKey: Key.headerHeight.rawValue)
            return v > 0 ? v : 58
        }
        set { defaults.set(newValue, forKey: Key.headerHeight.rawValue) }
    }

    static var marginTop: CGFloat {
        get { defaults.double(forKey: Key.marginTop.rawValue) }
        set { defaults.set(newValue, forKey: Key.marginTop.rawValue) }
    }

    static var marginBottom: CGFloat {
        get { defaults.double(forKey: Key.marginBottom.rawValue) }
        set { defaults.set(newValue, forKey: Key.marginBottom.rawValue) }
    }

    static var launchAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            do {
                if newValue {
                    try SMAppService.mainApp.register()
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("Launch at login error: \(error)")
            }
        }
    }
}
