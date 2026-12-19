// zoomkayit: Zoom toplantısını yalnız Zoom pencereleri + yalnız Zoom sesiyle kaydeder.
// Neden ScreenCaptureKit: sanal ses sürücüsü (BlackHole) gerektirmeden sistem sesini alır,
// başka pencereler Zoom'un üstünü kapatsa da Zoom'u ayrı çizer; kullanıcı Mac'i kullanmaya devam eder.
// Neden parça parça (15 dk): kayıt yarıda kesilirse (çökme, kapak) yalnız son parça riske girer.
import Foundation
import ScreenCaptureKit
import AVFoundation
import AppKit

let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : NSHomeDirectory() + "/Movies/Zoom-Kayit"
let segSaniye: Double = Double(ProcessInfo.processInfo.environment["ZK_PARCA"] ?? "") ?? 15 * 60
let fmt = DateFormatter(); fmt.dateFormat = "yyyy-MM-dd_HHmmss"
func log(_ s: String) { print("[\(fmt.string(from: Date()))] \(s)"); fflush(stdout) }

func toplantiPenceresi(_ c: SCShareableContent) -> SCWindow? {
    let anahtar = ["meeting", "toplantı", "toplanti", "webinar", "seminer", "share", "floating video", "annotation"]
    return c.windows.first { w in
        guard w.owningApplication?.bundleIdentifier == "us.zoom.xos" else { return false }; let t = (w.title ?? "").lowercased()
        // Neden boş başlık da sayılır: toplantıya ilk girişte pencere bir süre başlıksız geliyor (9 Ara).
        return (anahtar.contains { t.contains($0) } && w.frame.width > 200) || (t.isEmpty && w.frame.width > 600 && w.isOnScreen)
    }
}

final class Parca: NSObject, SCRecordingOutputDelegate, SCStreamDelegate {
    let url: URL; var stream: SCStream?; var bitti = false
    init(url: URL) { self.url = url }
    func baslat() async throws {
        let c = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: false)
        // Neden bütün us.zoom.* süreçleri: toplantı sesi bazen yardımcı süreçten (CptHost/caphost) çalınıyor,
        // yalnız ana uygulama süzülünce ses izi hiç yazılmıyor (10 Ara: 2. günün ilk 12 dk'sı sessiz kaldı).
        let zoomlar = c.applications.filter { ($0.bundleIdentifier).hasPrefix("us.zoom") }
        guard c.applications.contains(where: { $0.bundleIdentifier == "us.zoom.xos" }),
              let ekran = c.displays.first else { throw NSError(domain: "zk", code: 1, userInfo: [NSLocalizedDescriptionKey: "Zoom ya da ekran yok"]) }
        // Yalnız Zoom: görüntüde öbür pencereler yok, seste yalnız Zoom'un sesi var.
        // Ana "Zoom Workplace" penceresi (takvim) kayda girmesin (9 Ara: toplantı penceresinin önünü kapatıyordu).
        let haric = c.windows.filter { $0.owningApplication?.bundleIdentifier == "us.zoom.xos" && ($0.title ?? "").contains("Workplace") }
        let filtre = SCContentFilter(display: ekran, including: zoomlar, exceptingWindows: haric)
        let ay = SCStreamConfiguration()
        ay.width = (ekran.width / 2) * 2; ay.height = (ekran.height / 2) * 2
        ay.minimumFrameInterval = CMTime(value: 1, timescale: 15)
        ay.capturesAudio = true; ay.sampleRate = 48000; ay.channelCount = 2
        ay.excludesCurrentProcessAudio = true; ay.showsCursor = false; ay.queueDepth = 6
        let s = SCStream(filter: filtre, configuration: ay, delegate: self)
        let ka = SCRecordingOutputConfiguration()
        ka.outputURL = url; ka.outputFileType = .mp4; ka.videoCodecType = .hevc
        try s.addRecordingOutput(SCRecordingOutput(configuration: ka, delegate: self))
        try await s.startCapture(); stream = s
        log("parca basladi: \(url.lastPathComponent)")
    }
    func durdur() async {
        try? await stream?.stopCapture()
        for _ in 0..<60 { if bitti { break }; try? await Task.sleep(nanoseconds: 500_000_000) }
        stream = nil
    }
    func recordingOutputDidFinishRecording(_ o: SCRecordingOutput) { bitti = true; log("parca kapandi: \(url.lastPathComponent)") }
    func recordingOutput(_ o: SCRecordingOutput, didFailWithError e: Error) { bitti = true; log("kayit hatasi: \(e.localizedDescription)") }
    func stream(_ s: SCStream, didStopWithError e: Error) { log("akis durdu: \(e.localizedDescription)") }
}

final class Kayitci {
    var etkin: Parca?; var oturum = ""; var no = 0; var dosyalar: [URL] = []
    func yeniUrl() -> URL { no += 1; return URL(fileURLWithPath: "\(outDir)/\(oturum)_parca\(String(format: "%02d", no)).mp4") }
    func baslat() async throws {
        oturum = fmt.string(from: Date()); no = 0; dosyalar = []
        let p = Parca(url: yeniUrl()); try await p.baslat(); etkin = p; dosyalar.append(p.url)
        log("KAYIT BASLADI -> \(outDir)")
    }
    // Neden önce yenisi başlar sonra eskisi durur: parça geçişinde söz kaybolmasın (1 sn tekrar, kayıptan iyidir).
    func parcaDegistir() async throws {
        let p = Parca(url: yeniUrl()); try await p.baslat(); dosyalar.append(p.url)
        let eski = etkin; etkin = p; await eski?.durdur()
    }
    func durdur() async {
        await etkin?.durdur(); etkin = nil
        log("KAYIT DURDU (\(dosyalar.count) parca)")
        birlestir(dosyalar); dosyalar = []
    }
    func birlestir(_ liste: [URL]) {
        let var_ = liste.filter { FileManager.default.fileExists(atPath: $0.path) }
        guard !var_.isEmpty else { return }
        let txt = URL(fileURLWithPath: "\(outDir)/.liste_\(oturum).txt")
        try? var_.map { "file '\($0.path)'" }.joined(separator: "\n").write(to: txt, atomically: true, encoding: .utf8)
        let hedef = "\(outDir)/Zoom-Ders_\(oturum).mp4"
        let p = Process(); p.executableURL = URL(fileURLWithPath: "/opt/homebrew/bin/ffmpeg")
        p.arguments = ["-nostdin", "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", txt.path, "-c", "copy", "-tag:v", "hvc1", "-movflags", "+faststart", hedef]
        do { try p.run(); p.waitUntilExit() } catch { log("birlestirme calismadi: \(error)"); return }
        if p.terminationStatus == 0 {
            // Parçalar silinmez, "parcalar" klasörüne taşınır (kalıcı silme yok).
            let pk = "\(outDir)/parcalar"; try? FileManager.default.createDirectory(atPath: pk, withIntermediateDirectories: true)
            for u in var_ { try? FileManager.default.moveItem(atPath: u.path, toPath: "\(pk)/\(u.lastPathComponent)") }
            try? FileManager.default.removeItem(at: txt)
            log("TEK DOSYA HAZIR: \(hedef)")
        } else { log("birlestirme hatasi, parcalar yerinde duruyor") }
    }
}

try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
let k = Kayitci()
let elle = CommandLine.arguments.contains("--hemen")
var kayitta = false, yokSayaci = 0, parcaBas = Date()
signal(SIGINT, SIG_IGN); signal(SIGTERM, SIG_IGN)
for sg in [SIGINT, SIGTERM] {
    let src = DispatchSource.makeSignalSource(signal: sg, queue: .main)
    src.setEventHandler { Task { if kayitta { await k.durdur() }; exit(0) } }
    src.resume(); _ = Unmanaged.passRetained(src)
}
log("NOBET: Zoom toplantisi bekleniyor (Ctrl-C ile cikis). Klasor: \(outDir)")
Task {
    while true {
        do {
            let c = try await SCShareableContent.excludingDesktopWindows(true, onScreenWindowsOnly: false)
            let var_ = elle || toplantiPenceresi(c) != nil
            if var_ && !kayitta { try await k.baslat(); kayitta = true; yokSayaci = 0; parcaBas = Date() }
            else if var_ && kayitta {
                yokSayaci = 0
                if Date().timeIntervalSince(parcaBas) > segSaniye { try await k.parcaDegistir(); parcaBas = Date() }
            } else if !var_ && kayitta {
                yokSayaci += 1
                if yokSayaci >= 36 { await k.durdur(); kayitta = false }  // ~3 dk toplantı penceresi yoksa bitti say
            }
        } catch { log("hata: \(error.localizedDescription)"); kayitta = false }
        try? await Task.sleep(nanoseconds: 5_000_000_000)
    }
}
let uyg = NSApplication.shared; uyg.setActivationPolicy(.accessory); uyg.run()
