import AppKit
import SwiftUI

enum Pointer: String, CaseIterable { case telescopic = "Telescopic", hand = "Hand", paw = "Paw", arrow = "Arrow", purpleHand = "Purple Pop", pinkHand = "Pink Pop"
    var isMolded: Bool { self == .purpleHand || self == .pinkHand }
}
enum Ink: String, CaseIterable {
    case butter = "Butter", mint = "Mint", rose = "Rose", lilac = "Lilac", cloud = "Cloud"
    var color: Color {
        switch self {
        case .butter: return Color(red: 1, green: 0.82, blue: 0.32)
        case .mint: return Color(red: 0.53, green: 0.89, blue: 0.72)
        case .rose: return Color(red: 1, green: 0.57, blue: 0.62)
        case .lilac: return Color(red: 0.77, green: 0.69, blue: 1)
        case .cloud: return .white
        }
    }
}

final class Options: ObservableObject {
    @Published var active: Bool { didSet { save(active, "active") } }
    @Published var pointer: Pointer { didSet { save(pointer.rawValue, "pointer") } }
    @Published var ink: Ink { didSet { save(ink.rawValue, "ink") } }
    @Published var hideCursor: Bool { didSet { save(hideCursor, "hideCursor") } }
    @Published var angle: Double { didSet { save(angle, "angle") } }
    @Published var size: Double { didSet { save(size, "size") } }
    @Published var mood: Double { didSet { save(mood, "mood") } }
    @Published var effect: ClickEffect { didSet { save(effect.rawValue, "effect") } }
    @Published var duration: Double { didSet { save(duration, "duration") } }
    @Published var voice: String { didSet { save(voice, "voice") } }
    @Published var volume: Double { didSet { save(volume, "volume") } }
    @Published var custom: String { didSet { save(custom, "custom") } }
    @Published var presenting = false
    private func save(_ v: Any, _ k: String) { UserDefaults.standard.set(v, forKey: k) }
    init() {
        let d = UserDefaults.standard
        d.register(defaults: ["active": true, "hideCursor": true, "size": 1.5, "angle": 24.0, "mood": 0.5, "flash": true, "duration": 0.55, "volume": 0.45])
        active = d.bool(forKey: "active")
        pointer = Pointer(rawValue: d.string(forKey: "pointer") ?? "") ?? .telescopic
        ink = Ink(rawValue: d.string(forKey: "ink") ?? "") ?? .butter
        hideCursor = d.bool(forKey: "hideCursor")
        size = min(5, max(0.55, d.double(forKey: "size")))
        angle = min(180, max(-180, d.double(forKey: "angle")))
        mood = d.double(forKey: "mood")
        effect = ClickEffect(rawValue: d.string(forKey: "effect") ?? "") ?? (d.bool(forKey: "flash") ? .ring : .none)
        duration = min(1.2, max(0.2, d.double(forKey: "duration")))
        volume = d.double(forKey: "volume")
        voice = d.string(forKey: "voice") ?? "Muted"
        custom = d.string(forKey: "custom") ?? ""
    }
}

// Local origin is the tip. Shape and handle extend down and to the right.
func paintPointer(_ c: CGContext, type: Pointer, ink: Ink, size: CGFloat, angle: Double = 24, age: Double, energy: Double) {
    c.saveGState()
    defer { c.restoreGState() }
    c.scaleBy(x: size, y: size)
    let outline = CGColor(gray: 0.12, alpha: 1)
    let bounce = age < 0.45 ? sin(age * 26) * exp(-age * 9) * energy : 0
    c.rotate(by: angle * .pi / 180 + bounce * 0.13)
    c.translateBy(x: bounce * 8, y: 0)
    c.setLineJoin(.round)
    c.setLineCap(.round)
    func shape(_ path: CGPath, _ color: CGColor) {
        c.addPath(path)
        c.setFillColor(color)
        c.setStrokeColor(outline)
        c.setLineWidth(1.8)
        c.drawPath(using: .fillStroke)
    }
    let fill = NSColor(ink.color).cgColor
    if type == .telescopic {
        paintTelescopic(c, accent: fill)
        return
    }
    if type.isMolded {
        paintMoldedHand(c, pink: type == .pinkHand)
        return
    }
    if type == .arrow {
        let p = CGMutablePath()
        p.addLines(between: [CGPoint.zero, CGPoint(x: 31,y: 1), CGPoint(x: 21,y: 8), CGPoint(x: 35,y: 17), CGPoint(x: 30,y: 23), CGPoint(x: 16,y: 13), CGPoint(x: 13,y: 24)])
        p.closeSubpath()
        shape(p, fill)
        return
    }
    let rod = CGPath(roundedRect: CGRect(x: 27,y: 3,width: 54,height: 5), cornerWidth: 2.5, cornerHeight: 2.5, transform: nil)
    shape(rod, CGColor(gray: 0.78, alpha: 1))
    if type == .paw {
        shape(CGPath(ellipseIn: CGRect(x: 11,y: -5,width: 23,height: 23), transform: nil), fill)
        for (x,y) in [(0,-2),(4,-11),(13,-14),(22,-12)] {
            shape(CGPath(ellipseIn: CGRect(x: x,y: y,width: 9,height: 11), transform: nil), fill)
        }
        c.setFillColor(outline)
        c.fillEllipse(in: CGRect(x: 16,y: 1,width: 12,height: 10))
        return
    }
    let p = CGMutablePath()
    p.move(to: CGPoint(x: 2,y: -3))
    func curve(_ a: CGFloat,_ b: CGFloat,_ d: CGFloat,_ e: CGFloat,_ x: CGFloat,_ y: CGFloat) {
        p.addCurve(to: CGPoint(x:x,y:y),control1: CGPoint(x:a,y:b),control2: CGPoint(x:d,y:e))
    }
    curve(-2,-3,-2,3,2,4)
    p.addLine(to: CGPoint(x: 14,y: 5))
    curve(11,8,13,11,16,11)
    curve(14,14,17,17,20,16)
    curve(20,20,25,20,28,17)
    curve(33,15,36,10,35,4)
    curve(35,0,31,-2,27,-3)
    curve(23,-4,21,-13,17,-11)
    curve(14,-10,16,-6,18,-3)
    p.closeSubpath()
    // Model the palm with the selected ink so each swatch retains its hue.
    let tone = NSColor(ink.color).usingColorSpace(.sRGB) ?? NSColor(ink.color)
    let highlight = tone.blended(withFraction: 0.43, of: .white) ?? tone
    let shadow = tone.blended(withFraction: 0.30, of: .black) ?? tone
    c.saveGState()
    c.addPath(p)
    c.clip()
    if let wash = CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
                             colors: [highlight.cgColor, tone.cgColor, shadow.cgColor] as CFArray,
                             locations: [0, 0.52, 1]) {
        c.drawLinearGradient(wash, start: CGPoint(x: 12, y: -8), end: CGPoint(x: 22, y: 18),
                             options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
    }
    c.restoreGState()
    c.setStrokeColor(outline)
    c.setLineWidth(1.5)
    c.addPath(p)
    c.strokePath()

    // Separate the curled fingertips and the pad of the raised thumb.
    func crease(from start: CGPoint, through control: CGPoint, to end: CGPoint) {
        c.move(to: start)
        c.addQuadCurve(to: end, control: control)
        c.strokePath()
    }
    let creaseColor = shadow.blended(withFraction: 0.40, of: .black) ?? shadow
    c.setStrokeColor(creaseColor.cgColor)
    c.setLineWidth(0.95)
    crease(from: CGPoint(x: 14, y: 5), through: CGPoint(x: 17, y: 2), to: CGPoint(x: 21, y: 5))
    crease(from: CGPoint(x: 16, y: 11), through: CGPoint(x: 19, y: 7), to: CGPoint(x: 23, y: 9))
    crease(from: CGPoint(x: 20, y: 16), through: CGPoint(x: 22, y: 12), to: CGPoint(x: 26, y: 13))
    crease(from: CGPoint(x: 18, y: -3), through: CGPoint(x: 23, y: -3), to: CGPoint(x: 25, y: 1))
    c.setLineWidth(0.6)
    crease(from: CGPoint(x: 10, y: -2), through: CGPoint(x: 11, y: 0), to: CGPoint(x: 10.5, y: 1))
    let nail = CGPath(roundedRect: CGRect(x: 0.7, y: -2.2, width: 5.4, height: 2.9),
                      cornerWidth: 1.35, cornerHeight: 1.35, transform: nil)
    c.setFillColor(highlight.cgColor)
    c.addPath(nail)
    c.drawPath(using: .fillStroke)

    let cuff = CGPath(roundedRect: CGRect(x: 33, y: 1.4, width: 4.6, height: 9),
                      cornerWidth: 1.6, cornerHeight: 1.6, transform: nil)
    c.setFillColor(highlight.cgColor)
    c.setStrokeColor(outline)
    c.setLineWidth(1.0)
    c.addPath(cuff)
    c.drawPath(using: .fillStroke)
}

final class Glyph: NSView {
    override var isFlipped: Bool { true }
    let options: Options
    var age = 10.0
    var energy = 1.0
    var tip: CGPoint { CGPoint(x: bounds.midX, y: bounds.midY) }
    var flipX = false
    var flipY = false
    init(_ options: Options) { self.options = options; super.init(frame: .zero) }
    required init?(coder: NSCoder) { fatalError() }
    override func draw(_ dirtyRect: NSRect) {
        guard let c = NSGraphicsContext.current?.cgContext else { return }
        c.clear(bounds)
        c.saveGState()
        c.translateBy(x: tip.x, y: tip.y)
        c.scaleBy(x: flipX ? -1 : 1, y: flipY ? -1 : 1)
        paintPointer(c, type: options.pointer, ink: options.ink, size: options.size, angle: options.angle, age: age, energy: energy)
        c.restoreGState()
    }
}
