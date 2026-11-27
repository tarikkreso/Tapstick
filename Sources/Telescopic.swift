import AppKit

// Each section has a narrow specular highlight and a darker underside.
func paintTelescopic(_ c: CGContext, accent: CGColor) {
    let space = CGColorSpaceCreateDeviceRGB()
    func gray(_ value: CGFloat) -> CGColor { CGColor(gray: value, alpha: 1) }
    let steel = [gray(0.30), gray(0.98), gray(0.66), gray(0.25)]
    let walnut = [
        CGColor(red: 0.27, green: 0.12, blue: 0.05, alpha: 1),
        CGColor(red: 0.78, green: 0.48, blue: 0.24, alpha: 1),
        CGColor(red: 0.52, green: 0.26, blue: 0.11, alpha: 1),
        CGColor(red: 0.22, green: 0.10, blue: 0.04, alpha: 1)
    ]
    func section(_ x: CGFloat, _ length: CGFloat, _ width: CGFloat, _ radius: CGFloat, _ colors: [CGColor]) {
        let rect = CGRect(x: x, y: -width/2, width: length, height: width)
        let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
        let gradient = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: [0, 0.25, 0.58, 1])!
        c.saveGState()
        c.addPath(path)
        c.clip()
        c.drawLinearGradient(gradient, start: CGPoint(x: x,y: rect.minY), end: CGPoint(x: x,y: rect.maxY), options: [])
        c.restoreGState()
        c.addPath(path)
        c.setStrokeColor(gray(0.19))
        c.setLineWidth(0.45)
        c.strokePath()
    }
    section(3, 25, 2.8, 1, steel)
    section(25, 23, 4.1, 0.8, steel)
    section(46, 19, 5.6, 1, steel)
    section(62, 28, 10.5, 4, walnut)
    c.setLineWidth(0.45)
    c.setStrokeColor(CGColor(gray: 0.15, alpha: 0.35))
    for y in [-2.0, 0.6, 2.6] {
        c.move(to: CGPoint(x: 66, y: y))
        c.addQuadCurve(to: CGPoint(x: 86, y: y + 0.4), control: CGPoint(x: 78, y: y - 1.7))
        c.strokePath()
    }
    section(61, 4, 9.5, 1, steel)
    section(0, 6.5, 5.6, 2.7, [gray(0.25), gray(0.40), gray(0.20), gray(0.08)])
    section(66, 2.5, 10.4, 0.6, [gray(0.48), accent, accent, gray(0.2)])
}
