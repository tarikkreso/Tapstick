import AppKit
import SwiftUI
import Carbon
import Combine

final class Glass: NSPanel {
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    init(_ frame: NSRect, interactive: Bool) {
        super.init(contentRect: frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        // A tiny alpha gives the presentation surface a hit-testable background.
        backgroundColor = interactive ? NSColor.black.withAlphaComponent(0.005) : .clear
        hasShadow = false
        ignoresMouseEvents = !interactive
        hidesOnDeactivate = false
        level = NSWindow.Level(rawValue: NSWindow.Level.screenSaver.rawValue + (interactive ? 0 : 1))
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
        isReleasedWhenClosed = false
        isMovable = false
        animationBehavior = .none
    }
}
final class ShieldSurface: NSView {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) {}
    override func rightMouseDown(with event: NSEvent) {}
    override func otherMouseDown(with event: NSEvent) {}
    override func scrollWheel(with event: NSEvent) {}
}

final class Controller: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let options = Options()
    let systemCursor = SystemCursor()
    lazy var glyph = Glyph(options)
    lazy var overlay = Glass(NSRect(x: 0,y: 0,width: 410,height: 260), interactive: false)
    var stamps: [ClickStamp] = []
    var shields: [Glass] = []
    var status: NSStatusItem!
    var settings: NSWindow?
    var timer: Timer?
    var global: Any?
    var local: Any?
    var change: AnyCancellable?
    var keys: [UInt32: EventHotKeyRef] = [:]
    var lastTap = -100.0
    var energy = 1.0
    var lastPosition: NSPoint?
    var screens = NSScreen.screens.map(\.frame)
    var dirty = true
    var sounds: [String: NSSound] = [:]
    let clock = { ProcessInfo.processInfo.systemUptime }

    func applicationDidFinishLaunching(_ note: Notification) {
        overlay.contentView = glyph
        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        status.menu = NSMenu()
        status.menu?.delegate = self
        installKeys()
        change = options.objectWillChange.sink { [weak self] _ in
            DispatchQueue.main.async { self?.refresh() }
        }
        let mask: NSEvent.EventTypeMask = [.leftMouseDown, .rightMouseDown, .otherMouseDown]
        global = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self] _ in self?.click() }
        local = NSEvent.addLocalMonitorForEvents(matching: mask) { [weak self] event in
            self?.click()
            return event
        }
        NotificationCenter.default.addObserver(self, selector: #selector(displays), name: NSApplication.didChangeScreenParametersNotification, object: nil)
        refresh()
        if !UserDefaults.standard.bool(forKey: "welcomed") {
            showSettings()
            UserDefaults.standard.set(true, forKey: "welcomed")
        }
    }
    func refresh() {
        dirty = true
        status.button?.image = NSImage(systemSymbolName: options.presenting ? "play.rectangle.fill" : options.active ? "hand.point.up.left.fill" : "hand.point.up.left", accessibilityDescription: "Tapstick")
        status.button?.toolTip = "Tapstick"
        if options.active {
            let diameter = 2 * ceil(120 * options.size)
            let bounds = NSSize(width: diameter, height: diameter)
            if overlay.frame.size != bounds { overlay.setContentSize(bounds) }
            tick()
            if timer == nil {
                let next = Timer(timeInterval: 1/60, repeats: true) { [weak self] _ in self?.tick() }
                RunLoop.main.add(next, forMode: .common)
                timer = next
            }
        } else {
            systemCursor.restore()
            timer?.invalidate()
            timer = nil
            stamps.forEach { $0.panel.orderOut(nil) }
            overlay.orderOut(nil)
        }
    }
    func tick() {
        let pos = NSEvent.mouseLocation
        let now = clock()
        if options.active && options.hideCursor { systemCursor.maintainHidden(at: now) }
        else { systemCursor.restore() }
        for stamp in stamps where stamp.panel.isVisible { stamp.step(now) }
        let age = now - lastTap
        if dirty || age < 0.5 || glyph.age < 0.5 {
            glyph.age = age
            glyph.energy = energy
            glyph.needsDisplay = true
        }
        if pos != lastPosition || dirty {
            if let screen = screens.first(where: { $0.contains(pos) }) {
                let radians = options.angle * .pi / 180
                let dx = cos(radians)
                let dy = sin(radians)
                let left = pos.x - screen.minX, right = screen.maxX - pos.x
                let top = screen.maxY - pos.y, bottom = pos.y - screen.minY
                let width = (96 * abs(dx) + 12) * options.size
                let height = (96 * abs(dy) + 12) * options.size
                let flipX = dx >= 0 ? (right < width && left > right) : (left < width && right > left)
                let flipY = dy >= 0 ? (bottom < height && top > bottom) : (top < height && bottom > top)
                if glyph.flipX != flipX || glyph.flipY != flipY {
                    glyph.flipX = flipX
                    glyph.flipY = flipY
                    glyph.needsDisplay = true
                }
            }
            overlay.setFrameOrigin(NSPoint(x: pos.x - glyph.tip.x, y: pos.y - overlay.frame.height + glyph.tip.y))
            lastPosition = pos
        }
        if !overlay.isVisible { overlay.orderFrontRegardless() }
        dirty = false
    }
    func click() {
        guard options.active else { return }
        let now = clock()
        let quick = max(0, 1 - (now-lastTap)/0.45)
        energy = 0.35 + options.mood * 1.8 + quick * (0.4 + options.mood)
        if options.effect != .none {
            let stamp: ClickStamp
            if let idle = stamps.first(where: { !$0.panel.isVisible }) {
                stamp = idle
            } else if stamps.count >= 24, let oldest = stamps.min(by: { $0.start < $1.start }) {
                stamp = oldest
            } else {
                stamp = ClickStamp(frame: .zero)
                stamps.append(stamp)
            }
            stamp.show(at: NSEvent.mouseLocation, options: options, now: now)
        }
        lastTap = now
        tick()
        play()
    }
    func play() {
        let name = options.voice
        guard name != "Muted", options.volume > 0 else { return }
        let key = name == "Custom" ? options.custom : name
        if sounds[key] == nil {
            if name == "Custom" { sounds[key] = NSSound(contentsOfFile: key, byReference: false) }
            else { sounds[key] = NSSound(named: NSSound.Name(name)) }
        }
        if let sound = sounds[key] {
            sound.stop()
            sound.currentTime = 0
            sound.volume = Float(options.volume)
            sound.play()
        }
    }
    @objc func toggle() {
        if options.presenting { present() }
        options.active.toggle()
    }
    @objc func present() {
        guard keys[2] != nil else { return }
        options.presenting.toggle()
        if options.presenting {
            options.active = true
            settings?.orderOut(nil)
        }
        displays()
    }
    @objc func displays() {
        screens = NSScreen.screens.map(\.frame)
        shields.forEach { $0.orderOut(nil) }
        shields.removeAll()
        if options.presenting {
            shields = NSScreen.screens.map { screen in
                let panel = Glass(screen.frame, interactive: true)
                panel.contentView = ShieldSurface(frame: screen.frame)
                panel.orderFrontRegardless()
                return panel
            }
        }
        dirty = true
    }
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        func item(_ label: String, _ action: Selector) -> NSMenuItem {
            let item = menu.addItem(withTitle: label, action: action, keyEquivalent: "")
            item.target = self
            return item
        }
        _ = item((options.active ? "Hide pointer" : "Show pointer") + (keys[1] == nil ? "" : "    ⌃⌥P"), #selector(toggle))
        if keys[2] != nil {
            _ = item("Start presentation    ⌃⌥T", #selector(present))
        }
        menu.addItem(.separator())
        _ = item("Settings…", #selector(showSettings))
        _ = item("Quit Tapstick", #selector(quit))
    }
    func applicationWillTerminate(_ notification: Notification) { systemCursor.restore() }
    @objc func quit() { NSApp.terminate(nil) }
    @objc func showSettings() {
        if settings == nil {
            let content = Preferences(o: options, controller: self)
            let window = NSWindow(contentViewController: NSHostingController(rootView: content))
            window.title = "Tapstick"
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.isReleasedWhenClosed = false
            window.center()
            settings = window
        }
        settings?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !options.presenting { showSettings() }
        return true
    }
    func installKeys() {
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let result = InstallEventHandler(GetEventDispatcherTarget(), { _, event, context in
            guard let context, let event else { return OSStatus(eventNotHandledErr) }
            var key = EventHotKeyID()
            let result = GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID), nil, MemoryLayout<EventHotKeyID>.size, nil, &key)
            guard result == noErr, key.signature == 0x5453544B else { return OSStatus(eventNotHandledErr) }
            let app = Unmanaged<Controller>.fromOpaque(context).takeUnretainedValue()
            if key.id == 1 { app.toggle() } else { app.present() }
            return noErr
        }, 1, &spec, Unmanaged.passUnretained(self).toOpaque(), nil)
        guard result == noErr else { return }
        for (id, code) in [(UInt32(1), kVK_ANSI_P), (UInt32(2), kVK_ANSI_T)] {
            var ref: EventHotKeyRef?
            if RegisterEventHotKey(UInt32(code), UInt32(controlKey | optionKey), EventHotKeyID(signature: 0x5453544B, id: id), GetEventDispatcherTarget(), 0, &ref) == noErr {
                keys[id] = ref
            }
        }
    }
}
