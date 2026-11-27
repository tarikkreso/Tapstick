import AppKit

final class SystemCursor {
    private typealias Visibility = @convention(c) () -> UInt32

    private var ownsHide = false
    private var nextCheck = 0.0
    private lazy var visibility = Self.enableBackgroundHiding()

    private static func enableBackgroundHiding() -> Visibility? {
        // WindowServer normally restricts cursor changes to the frontmost app.
        guard let symbols = dlopen(nil, RTLD_LAZY) else { return nil }
        defer { dlclose(symbols) }
        if let connection = dlsym(symbols, "CGSMainConnectionID"),
           let property = dlsym(symbols, "CGSSetConnectionProperty") {
            typealias Connection = @convention(c) () -> UInt32
            typealias Property = @convention(c) (UInt32, UInt32, CFString, CFTypeRef) -> Int32
            let id = unsafeBitCast(connection, to: Connection.self)()
            _ = unsafeBitCast(property, to: Property.self)(id, id, "SetsCursorInBackground" as CFString, kCFBooleanTrue)
        }
        return dlsym(symbols, "CGCursorIsVisible").map { unsafeBitCast($0, to: Visibility.self) }
    }

    func maintainHidden(at now: Double) {
        guard now >= nextCheck else { return }
        nextCheck = now + 0.2
        let isVisible = visibility
        if ownsHide {
            guard let isVisible, isVisible() != 0 else { return }
            // Balance the previous request before reapplying it.
            restore()
            nextCheck = now + 0.2
            guard !ownsHide else { return }
        }
        ownsHide = CGDisplayHideCursor(CGMainDisplayID()) == .success
    }

    func restore() {
        nextCheck = 0
        guard ownsHide else { return }
        if CGDisplayShowCursor(CGMainDisplayID()) == .success { ownsHide = false }
    }
}
