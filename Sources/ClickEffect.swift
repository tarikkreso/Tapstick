import AppKit

enum ClickEffect: String, CaseIterable {
    case ring = "Ring", echo = "Double ripple", sparks = "Sparks", target = "Focus brackets", confetti = "Confetti", none = "Off"

    func draw(_ c: CGContext, progress p: Double, ink: Ink) {
        guard self != .none, (0..<1).contains(p) else { return }
        c.saveGState()
        defer { c.restoreGState() }
        let color = NSColor(ink.color).cgColor
        let travel = 1 - pow(1 - p, 2)
        c.setAlpha(1 - p*p)
        c.setStrokeColor(color)
        c.setFillColor(color)
        c.setShadow(offset: .zero, blur: 1.6, color: CGColor(gray: 0, alpha: 0.65))
        c.setLineWidth(2.3 - p)
        c.setLineCap(.round)
        func ring(_ radius: Double) {
            c.strokeEllipse(in: CGRect(x: -radius, y: -radius, width: 2*radius, height: 2*radius))
        }
        switch self {
        case .none: break
        case .ring: ring(4 + 22*travel)
        case .echo:
            ring(4 + 30*travel)
            if p > 0.16 { ring(2 + 22*(p-0.16)) }
        case .sparks:
            for _ in 0..<8 {
                c.move(to: CGPoint(x: 6 + 23*travel, y: 0))
                c.addLine(to: CGPoint(x: 15 + 17*travel, y: 0))
                c.strokePath()
                c.rotate(by: .pi / 4)
            }
        case .target:
            let r = 10 + 16*pow(1-p, 2)
            for _ in 0..<4 {
                c.move(to: CGPoint(x: r-6,y: r))
                c.addLine(to: CGPoint(x: r,y: r))
                c.addLine(to: CGPoint(x: r,y: r-6))
                c.strokePath()
                c.rotate(by: .pi / 2)
            }
        case .confetti:
            for i in 0..<12 {
                let a = Double(i) * .pi / 6
                let r = 5 + Double(22 + i%3*4)*travel
                c.saveGState()
                c.translateBy(x: cos(a)*r, y: sin(a)*r + 13*p*p)
                c.rotate(by: a + p*4)
                c.setFillColor(i.isMultiple(of: 3) ? color : NSColor(calibratedHue: CGFloat(i)/12, saturation: 0.64, brightness: 1, alpha: 1).cgColor)
                c.fill(CGRect(x: -1.4,y: -2.6,width: 2.8,height: 5.2))
                c.restoreGState()
            }
        }
    }
}

// One short-lived drawing per click keeps the effect at the point of contact.
final class ClickStamp: NSView {
    override var isFlipped: Bool { true }
    let panel = Glass(.zero, interactive: false)
    var effect = ClickEffect.ring
    var ink = Ink.butter
    var size = 1.0
    var duration = 0.5
    var start = 0.0
    var progress = 0.0

    func show(at point: CGPoint, options: Options, now: Double) {
        effect = options.effect
        ink = options.ink
        size = options.size
        duration = options.duration
        start = now
        progress = 0
        if panel.contentView !== self { panel.contentView = self }
        let radius = ceil(52 * size)
        panel.setFrame(CGRect(x: point.x-radius,y: point.y-radius,width: 2*radius,height: 2*radius), display: false)
        needsDisplay = true
        panel.orderFrontRegardless()
    }
    func step(_ now: Double) {
        progress = (now-start)/duration
        if progress >= 1 { panel.orderOut(nil) }
        else { needsDisplay = true }
    }
    override func draw(_ dirtyRect: NSRect) {
        guard let c = NSGraphicsContext.current?.cgContext else { return }
        c.clear(bounds)
        c.saveGState()
        c.translateBy(x: bounds.midX, y: bounds.midY)
        c.scaleBy(x: size, y: size)
        effect.draw(c, progress: progress, ink: ink)
        c.restoreGState()
    }
}
