import Foundation

/// Centralised runtime configuration shared between the application and widget targets.
public enum WidgetEnvironment {
    private static let queue = DispatchQueue(label: "com.webapiclient.widget.environment", attributes: .concurrent)
    private static var _suiteName: String = "group.com.example.webapiclient"

    public static var suiteName: String {
        queue.sync { _suiteName }
    }

    public static func configure(appGroupSuiteName: String) {
        guard !appGroupSuiteName.isEmpty else { return }
        queue.async(flags: .barrier) {
            _suiteName = appGroupSuiteName
        }
    }
}
