// perde: ekranın altında her zaman üstte duran yarı saydam altyazı şeridi.
// stdin'den satır okur: "TURKCE<TAB>ASIL". Sürüklenebilir. Çıkış: stdin kapanınca.
import Cocoa
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let ekran = NSScreen.main!.visibleFrame
let gen = min(ekran.width * 0.8, 1300.0), yuk = 170.0
let panel = NSPanel(contentRect: NSRect(x: ekran.midX - gen/2, y: ekran.minY + 40, width: gen, height: yuk),
                    styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
panel.level = .screenSaver
panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
panel.isOpaque = false; panel.backgroundColor = .clear; panel.hasShadow = false
panel.isMovableByWindowBackground = true; panel.ignoresMouseEvents = false
let kutu = NSView(frame: NSRect(x: 0, y: 0, width: gen, height: yuk))
kutu.wantsLayer = true; kutu.layer?.backgroundColor = NSColor(white: 0, alpha: 0.72).cgColor; kutu.layer?.cornerRadius = 14
func etiket(_ boy: CGFloat, _ renk: NSColor) -> NSTextField {
    let t = NSTextField(wrappingLabelWithString: ""); t.font = .systemFont(ofSize: boy, weight: .semibold)
    t.textColor = renk; t.alignment = .center; t.maximumNumberOfLines = 3; t.lineBreakMode = .byWordWrapping
    t.isSelectable = false; return t
}
let tr = etiket(30, .white), asil = etiket(16, NSColor(white: 0.75, alpha: 1))
tr.frame = NSRect(x: 20, y: 40, width: gen - 40, height: yuk - 50)
asil.frame = NSRect(x: 20, y: 8, width: gen - 40, height: 30)
asil.maximumNumberOfLines = 1; asil.lineBreakMode = .byTruncatingHead
kutu.addSubview(tr); kutu.addSubview(asil); panel.contentView = kutu
tr.stringValue = "Canlı altyazı hazır, konuşma bekleniyor…"
panel.orderFrontRegardless()
DispatchQueue.global().async {
    while let satir = readLine() {
        let p = satir.components(separatedBy: "\t")
        DispatchQueue.main.async { tr.stringValue = p[0]; asil.stringValue = p.count > 1 ? p[1] : "" }
    }
    DispatchQueue.main.async { NSApp.terminate(nil) }
}
app.run()
