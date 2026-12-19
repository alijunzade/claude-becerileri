// zoomses: Zoom sürecinin hoparlöre giden sesini Core Audio süreç musluğuyla (process tap, macOS 14.4+) kaydeder.
// Neden: ScreenCaptureKit 10 Ara'da Zoom sesini hiç yazmadı (ses yankı giderme aygıtından çıkıyor).
// Musluk hoparlöre giden karışımı doğrudan alır; mikrofon ve oda gürültüsü girmez.
// Kullanım: zoomses <cikti.caf> [pid]   (pid yoksa zoom.us bulunur). Ctrl-C / SIGTERM ile düzgün kapanır.
import Foundation
import CoreAudio
import AudioToolbox
import AVFoundation

func hata(_ s: String) -> Never { FileHandle.standardError.write((s + "\n").data(using: .utf8)!); exit(1) }
let args = CommandLine.arguments
guard args.count >= 2 else { hata("kullanim: zoomses <cikti.caf> [pid]") }
let cikti = URL(fileURLWithPath: args[1])

func zoomPid() -> pid_t? {
    let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep"); p.arguments = ["-x", "zoom.us"]
    let pipe = Pipe(); p.standardOutput = pipe; try? p.run(); p.waitUntilExit()
    let s = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
    return s.split(separator: "\n").first.flatMap { pid_t($0) }
}
let pid: pid_t = args.count >= 3 ? pid_t(args[2])! : (zoomPid() ?? { hata("zoom.us yok") }())

var adr = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyTranslatePIDToProcessObject,
                                     mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
var pidVar = pid; var procObj = AudioObjectID(0); var sz = UInt32(MemoryLayout<AudioObjectID>.size)
var st = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &adr, UInt32(MemoryLayout<pid_t>.size), &pidVar, &sz, &procObj)
guard st == noErr, procObj != 0 else { hata("surec nesnesi yok: \(st)") }

let tarif = CATapDescription(stereoMixdownOfProcesses: [procObj])
tarif.uuid = UUID(); tarif.muteBehavior = .unmuted; tarif.isPrivate = true; tarif.name = "zoomses"
var tapID = AudioObjectID(0)
st = AudioHardwareCreateProcessTap(tarif, &tapID)
guard st == noErr else { hata("musluk acilamadi: \(st)") }

// Musluğu bir birleşik aygıta bağla; çıkış aygıtı saat kaynağı olur.
var adr2 = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDefaultSystemOutputDevice,
                                      mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
var cikisID = AudioObjectID(0); sz = UInt32(MemoryLayout<AudioObjectID>.size)
AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &adr2, 0, nil, &sz, &cikisID)
var adr3 = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyDeviceUID, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
var uidCF: CFString = "" as CFString; sz = UInt32(MemoryLayout<CFString>.size)
_ = withUnsafeMutablePointer(to: &uidCF) { AudioObjectGetPropertyData(cikisID, &adr3, 0, nil, &sz, $0) }
let cikisUID = uidCF as String

let aygitUID = UUID().uuidString
let tarifAygit: [String: Any] = [
    kAudioAggregateDeviceNameKey: "zoomses-aygit", kAudioAggregateDeviceUIDKey: aygitUID,
    kAudioAggregateDeviceMainSubDeviceKey: cikisUID, kAudioAggregateDeviceIsPrivateKey: true,
    kAudioAggregateDeviceIsStackedKey: false, kAudioAggregateDeviceTapAutoStartKey: true,
    kAudioAggregateDeviceSubDeviceListKey: [[kAudioSubDeviceUIDKey: cikisUID]],
    kAudioAggregateDeviceTapListKey: [[kAudioSubTapDriftCompensationKey: true, kAudioSubTapUIDKey: tarif.uuid.uuidString]]]
var aygit = AudioObjectID(0)
st = AudioHardwareCreateAggregateDevice(tarifAygit as CFDictionary, &aygit)
guard st == noErr else { hata("birlesik aygit acilamadi: \(st)") }

var adr4 = AudioObjectPropertyAddress(mSelector: kAudioTapPropertyFormat, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
var asbd = AudioStreamBasicDescription(); sz = UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
AudioObjectGetPropertyData(tapID, &adr4, 0, nil, &sz, &asbd)
guard let bicim = AVAudioFormat(streamDescription: &asbd) else { hata("bicim okunamadi") }
let dosya: AVAudioFile
do { dosya = try AVAudioFile(forWriting: cikti, settings: bicim.settings, commonFormat: .pcmFormatFloat32, interleaved: bicim.isInterleaved) }
catch { hata("dosya acilamadi: \(error)") }

var procID: AudioDeviceIOProcID?
let kuyruk = DispatchQueue(label: "zoomses")
st = AudioDeviceCreateIOProcIDWithBlock(&procID, aygit, kuyruk) { _, girdi, _, _, _ in
    guard let tampon = AVAudioPCMBuffer(pcmFormat: bicim, bufferListNoCopy: girdi, deallocator: nil) else { return }
    try? dosya.write(from: tampon)
}
guard st == noErr, let procID else { hata("io proc yok: \(st)") }
st = AudioDeviceStart(aygit, procID)
guard st == noErr else { hata("baslamadi: \(st)") }
print("SES KAYDI BASLADI pid=\(pid) -> \(cikti.path) \(Int(bicim.sampleRate)) Hz \(bicim.channelCount) kanal"); fflush(stdout)

func kapat() {
    AudioDeviceStop(aygit, procID); AudioDeviceDestroyIOProcID(aygit, procID)
    AudioHardwareDestroyAggregateDevice(aygit); AudioHardwareDestroyProcessTap(tapID)
    print("SES KAYDI KAPANDI"); exit(0)
}
signal(SIGINT, SIG_IGN); signal(SIGTERM, SIG_IGN)
for sg in [SIGINT, SIGTERM] {
    let s = DispatchSource.makeSignalSource(signal: sg, queue: kuyruk); s.setEventHandler { kapat() }; s.resume(); _ = Unmanaged.passRetained(s)
}
dispatchMain()
