import AppKit

final class SystemCursor {
    private var ownsHide = false
    init() {
        // WindowServer normally restricts cursor changes to the frontmost app.
        // Resolve the optional background capability at runtime for compatibility.
        guard let symbols = dlopen(nil, RTLD_LAZY) else { return }
        defer { dlclose(symbols) }
        guard let connection = dlsym(symbols, "CGSMainConnectionID"),
              let property = dlsym(symbols, "CGSSetConnectionProperty") else { return }
        typealias Connection = @convention(c) () -> UInt32
        typealias Property = @convention(c) (UInt32, UInt32, CFString, CFTypeRef) -> Int32
        let id = unsafeBitCast(connection, to: Connection.self)()
        _ = unsafeBitCast(property, to: Property.self)(id, id, "SetsCursorInBackground" as CFString, kCFBooleanTrue)
    }

    func setHidden(_ hidden: Bool) {
        guard hidden != ownsHide else { return }
        let display = CGMainDisplayID()
        let result = hidden ? CGDisplayHideCursor(display) : CGDisplayShowCursor(display)
        if result == .success { ownsHide = hidden }
    }
}
