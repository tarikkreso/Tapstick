import AppKit

if CommandLine.arguments.count == 3, CommandLine.arguments[1] == "--draw-icon" {
    let space = CGColorSpaceCreateDeviceRGB()
    let ctx = CGContext(data: nil,width: 1024,height: 1024,bitsPerComponent: 8,bytesPerRow: 4096,space: space,bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.setFillColor(CGColor(red:0.15,green:0.20,blue:0.16,alpha:1))
    ctx.addPath(CGPath(roundedRect: CGRect(x: 50,y:50,width:924,height:924), cornerWidth:195,cornerHeight:195,transform:nil))
    ctx.fillPath()
    ctx.translateBy(x: 166,y: 692)
    ctx.scaleBy(x: 1,y:-1)
    paintPointer(ctx,type:.hand,ink:.butter,size:9,age:1,energy:1,flash:false)
    let png = NSBitmapImageRep(cgImage:ctx.makeImage()!).representation(using:.png,properties:[:])!
    try png.write(to:URL(fileURLWithPath:CommandLine.arguments[2]))
} else {
    let app = NSApplication.shared
    let controller = Controller()
    app.setActivationPolicy(.accessory)
    app.delegate = controller
    app.run()
}
