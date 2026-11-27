import AppKit

func paintMoldedHand(_ c: CGContext, pink: Bool) {
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let base = pink ? NSColor(srgbRed: 0.97, green: 0.16, blue: 0.58, alpha: 1)
                    : NSColor(srgbRed: 0.51, green: 0.22, blue: 0.73, alpha: 1)
    func mix(_ fraction: CGFloat, _ with: NSColor) -> CGColor {
        (base.blended(withFraction: fraction, of: with) ?? base).cgColor
    }
    let dark = mix(0.43, .black), light = mix(0.57, .white)
    let resin = [dark, light, base.cgColor, mix(0.32, .black)]
    let silver = [0.23, 0.99, 0.55, 0.17].map { CGColor(gray: $0, alpha: 1) }
    func finish(_ path: CGPath, colors: [CGColor], from: CGPoint, to: CGPoint) {
        c.saveGState()
        c.addPath(path)
        c.clip()
        let gradient = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: [0, 0.24, 0.58, 1])!
        c.drawLinearGradient(gradient, start: from, end: to, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        c.restoreGState()
    }
    func rounded(_ rect: CGRect, radius: CGFloat, colors: [CGColor]) {
        let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
        finish(path, colors: colors, from: CGPoint(x: rect.midX, y: rect.minY), to: CGPoint(x: rect.midX, y: rect.maxY))
    }
    rounded(CGRect(x: 32,y: -2,width: 25,height: 4), radius: 1, colors: silver)
    rounded(CGRect(x: 55,y: -2.7,width: 22,height: 5.4), radius: 1.2, colors: silver)
    rounded(CGRect(x: 74,y: -3.8,width: 17,height: 7.6), radius: 2.8, colors: resin)

    // The fingertip is the hotspot. The thumb splays out beside the palm.
    let palm = CGMutablePath()
    palm.move(to: .zero)
    func curve(_ a: CGFloat,_ b: CGFloat,_ d: CGFloat,_ e: CGFloat,_ x: CGFloat,_ y: CGFloat) {
        palm.addCurve(to: CGPoint(x:x,y:y),control1: CGPoint(x:a,y:b),control2: CGPoint(x:d,y:e))
    }
    curve(0,-2,2,-3.2,4,-3)
    curve(10,-2.9,15,-2.4,21,-2.8)
    curve(18,-5.5,14,-9,14.6,-12)
    curve(15.2,-15.7,19,-15.7,21,-13)
    curve(24,-9.2,28,-7.9,32,-5)
    curve(35,-3,36,1.5,33.5,5)
    curve(29,10,23,12.5,18.5,10.4)
    curve(15,9,14.6,5.4,16.8,3.1)
    curve(11,3.3,6,3.3,2.5,2.8)
    curve(0.8,2.5,0,1.4,0,0)
    palm.closeSubpath()
    finish(palm, colors: resin, from: CGPoint(x:15,y:-8), to: CGPoint(x:22,y:11))

    // Short specular reflections follow the two extended digits.
    c.setLineCap(.round)
    c.setStrokeColor(mix(0.72, .white).copy(alpha: 0.72)!)
    c.setLineWidth(0.95)
    c.move(to: CGPoint(x:2.6,y:-1.45))
    c.addQuadCurve(to: CGPoint(x:14,y:-1.5),control: CGPoint(x:6,y:-2.1))
    c.strokePath()
    c.move(to: CGPoint(x:16.7,y:-12.8))
    c.addQuadCurve(to: CGPoint(x:20.1,y:-9.4),control: CGPoint(x:18.1,y:-12.4))
    c.strokePath()

    // Overlapping, rounded knuckles give the molded fist its raised profile.
    for (x,y,tilt) in [(15.9,3.3,0.14),(18.8,6.4,0.20),(21.7,9.1,0.28)] {
        c.saveGState()
        c.translateBy(x:x,y:y)
        c.rotate(by:tilt)
        rounded(CGRect(x:-3.4,y:-2.55,width:9.2,height:5.1),radius:2.55,colors:resin)
        c.restoreGState()
    }
    c.saveGState()
    c.translateBy(x:33.5,y:0.4)
    c.rotate(by:0.10)
    rounded(CGRect(x:-1.9,y:-5.9,width:4.4,height:11.8),radius:1.8,colors:resin)
    c.restoreGState()
}
