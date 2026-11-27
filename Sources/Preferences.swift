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
                    TimelineView(.explicit((0...30).map { hit.addingTimeInterval(Double($0) / 60) })) { time in
                        Canvas { context, canvas in
                            let age = time.date.timeIntervalSince(hit)
                            for x in stride(from: 8, to: Int(canvas.width), by: 16) {
                                for y in stride(from: 8, to: Int(canvas.height), by: 16) {
                                    context.fill(Path(ellipseIn: CGRect(x:x,y:y,width:2,height:2)), with: .color(.white.opacity(0.14)))
                                }
                            }
                            context.withCGContext { c in
                                c.translateBy(x: canvas.width*0.4,y: canvas.height*0.43)
                                paintPointer(c, type: o.pointer, ink: o.ink, size: o.size*1.45, age: max(0,age), energy: 0.35+o.mood*1.8, flash: o.flash)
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
                    }.labelsHidden().pickerStyle(.segmented)
                }
                GridRow {
                    Text("Color")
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
                GridRow { Text("Size"); Slider(value: $o.size, in: 0.55...2.1).accessibilityLabel("Pointer size") }
                GridRow { Text("Tap energy"); Slider(value: $o.mood, in: 0...1).accessibilityLabel("Tap energy") }
                GridRow { Text("Tap flash"); Toggle("Show ring on click", isOn: $o.flash) }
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
        .tint(accent).padding(22).frame(width: 428)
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
