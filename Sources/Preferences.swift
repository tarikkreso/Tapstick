import SwiftUI
import UniformTypeIdentifiers

struct Preferences: View {
    @ObservedObject var o: Options
    let controller: Controller
    @State private var hit = Date.distantPast
    @State private var fileError = false
    let accent = Color(red: 0.36, green: 0.43, blue: 0.19)
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Tapstick").font(.system(size: 30, weight: .bold, design: .rounded))
                Spacer()
                Toggle("Pointer on", isOn: $o.active).toggleStyle(.switch)
            }
            Button {
                hit = Date()
                if !o.active { controller.play() }
            } label: {
                ZStack(alignment: .bottomLeading) {
                    TimelineView(.explicit((0...72).map { hit.addingTimeInterval(Double($0) / 60) })) { time in
                        Canvas { context, canvas in
                            let age = time.date.timeIntervalSince(hit)
                            for x in stride(from: 8, to: Int(canvas.width), by: 16) {
                                for y in stride(from: 8, to: Int(canvas.height), by: 16) {
                                    context.fill(Path(ellipseIn: CGRect(x:x,y:y,width:2,height:2)), with: .color(.white.opacity(0.14)))
                                }
                            }
                            context.withCGContext { c in
                                let radians = o.angle * .pi / 180
                                let length = o.size * 72
                                let previewScale = min(1, (canvas.height-20)/(abs(sin(radians))*length + 16*o.size), (canvas.width-20)/(abs(cos(radians))*length + 16*o.size))
                                c.translateBy(x: canvas.width/2 - cos(radians)*length*previewScale/2, y: canvas.height/2 - sin(radians)*length*previewScale/2)
                                c.scaleBy(x: previewScale, y: previewScale)
                                c.saveGState()
                                c.scaleBy(x: o.size, y: o.size)
                                o.effect.draw(c, progress: max(0,age)/o.duration, ink: o.ink)
                                c.restoreGState()
                                paintPointer(c, type: o.pointer, ink: o.ink, size: o.size*0.8, angle: o.angle, age: max(0,age), energy: 0.35+o.mood*1.8)
                            }
                        }
                    }
                    Label("Click to try", systemImage: "cursorarrow.click").font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.8)).padding(12)
                }
                .frame(height: 122)
                .background(Color(red:0.14,green:0.18,blue:0.15))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }.buttonStyle(.plain).accessibilityLabel("Test pointer")
            Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 13) {
                GridRow {
                    Text("Pointer")
                    Picker("Pointer style", selection: $o.pointer) {
                        ForEach(Pointer.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }.labelsHidden().pickerStyle(.menu)
                }
                GridRow {
                    Text(o.pointer.isMolded ? "Effect color" : "Color")
                    HStack(spacing: 9) {
                        ForEach(Ink.allCases, id: \.self) { ink in
                            Button { o.ink = ink } label: {
                                Circle().fill(ink.color).frame(width: 25,height: 25)
                                    .overlay(Circle().stroke(.primary.opacity(0.25)))
                                    .overlay { if o.ink == ink { Image(systemName: "checkmark").font(.caption.bold()).foregroundStyle(.black) } }
                            }.buttonStyle(.plain).accessibilityLabel(ink.rawValue).help(ink.rawValue)
                        }
                    }
                }
                GridRow { Text("System cursor"); Toggle("Hide while Tapstick is on", isOn: $o.hideCursor) }
                GridRow {
                    Text("Size")
                    HStack {
                        Slider(value: $o.size, in: 0.55...5).accessibilityLabel("Pointer size")
                        Text(o.size.formatted(.percent)).monospacedDigit().frame(width: 48)
                    }
                }
                GridRow {
                    Text("Angle")
                    HStack {
                        Slider(value: $o.angle, in: -180...180, step: 1).accessibilityLabel("Pointer angle")
                        Text("\(Int(o.angle))°").monospacedDigit().frame(width: 48)
                    }
                }
                GridRow { Text("Tap energy"); Slider(value: $o.mood, in: 0...1).accessibilityLabel("Tap energy") }
                GridRow {
                    Text("After click")
                    Picker("After-click effect", selection: $o.effect) {
                        ForEach(ClickEffect.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }.labelsHidden()
                }
                GridRow {
                    Text("Duration")
                    HStack {
                        Slider(value: $o.duration, in: 0.2...1.2, step: 0.05).accessibilityLabel("Effect duration")
                        Text(o.duration.formatted(.number.precision(.fractionLength(2))) + " s")
                            .font(.caption.monospacedDigit())
                    }.disabled(o.effect == .none)
                }
                GridRow {
                    Text("Sound")
                    HStack {
                        Picker("Tap sound", selection: $o.voice) {
                            ForEach(["Muted","Pop","Tink","Morse"] + (o.custom.isEmpty ? [] : ["Custom"]), id: \.self) {
                                Text($0 == "Custom" ? URL(fileURLWithPath:o.custom).lastPathComponent : $0).tag($0)
                            }
                        }.labelsHidden()
                        Button("Choose file…") { chooseFile() }
                    }
                }
                GridRow { Text("Volume"); Slider(value: $o.volume, in: 0...1).disabled(o.voice == "Muted").accessibilityLabel("Tap volume") }
            }
            Divider()
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Presentation mode").font(.headline)
                    Text(controller.keys[2] == nil ? "Shortcut unavailable. Check for a conflict with ⌃⌥T." : "Clicks only tap. Press ⌃⌥T to return.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Button("Start") { controller.present() }.disabled(controller.keys[2] == nil)
            }
        }
        .tint(accent).padding(22).frame(width: 460)
        .alert("This audio file could not be opened.", isPresented: $fileError) { Button("OK") {} }
    }
    func chooseFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.audio]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let clip = NSSound(contentsOf: url, byReference: false) else { fileError = true; return }
        controller.sounds[url.path] = clip
        o.custom = url.path
        o.voice = "Custom"
        controller.play()
    }
}
