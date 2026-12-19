// zoomakis: Zoom'un hoparlöre giden sesini (Core Audio process tap) 16 kHz mono Int16 olarak stdout'a akıtır.
// zoomses.swift temelinde. Kullanım: zoomakis [pid] | tuketici
import Foundation
import CoreAudio
import AudioToolbox
import AVFoundation

func hata(_ s: String) -> Never { FileHandle.standardError.write((s + "\n").data(using: .utf8)!); exit(1) }
let args = CommandLine.arguments
func zoomPid() -> pid_t? {
    let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/pgrep"); p.arguments = ["-x", "zoom.us"]
    let pipe = Pipe(); p.standardOutput = pipe; try? p.run(); p.waitUntilExit()
    let s = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
    return s.split(separator: "\n").first.flatMap { pid_t($0) }
}
let pid: pid_t = args.count >= 2 ? pid_t(args[1])! : (zoomPid() ?? { hata("zoom.us yok") }())

var adr = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyTranslatePIDToProcessObject,
                                     mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
var pidVar = pid; var procObj = AudioObjectID(0); var sz = UInt32(MemoryLayout<AudioObjectID>.size)
var st = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &adr, UInt32(MemoryLayout<pid_t>.size), &pidVar, &sz, &procObj)
guard st == noErr, procObj != 0 else { hata("surec nesnesi yok: \(st)") }

let tarif = CATapDescription(stereoMixdownOfProcesses: [procObj])
tarif.uuid = UUID(); tarif.muteBehavior = .unmuted; tarif.isPrivate = true; tarif.name = "zoomakis"
var tapID = AudioObjectID(0)
st = AudioHardwareCreateProcessTap(tarif, &tapID)
guard st == noErr else { hata("musluk acilamadi: \(st)") }

var adr2 = AudioObjectPropertyAddress(mSelector: kAudioHardwarePropertyDefaultSystemOutputDevice,
                                      mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
var cikisID = AudioObjectID(0); sz = UInt32(MemoryLayout<AudioObjectID>.size)
AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &adr2, 0, nil, &sz, &cikisID)
var adr3 = AudioObjectPropertyAddress(mSelector: kAudioDevicePropertyDeviceUID, mScope: kAudioObjectPropertyScopeGlobal, mElement: kAudioObjectPropertyElementMain)
var uidCF: CFString = "" as CFString; sz = UInt32(MemoryLayout<CFString>.size)
_ = withUnsafeMutablePointer(to: &uidCF) { AudioObjectGetPropertyData(cikisID, &adr3, 0, nil, &sz, $0) }
let cikisUID = uidCF as String

let tarifAygit: [String: Any] = [
    kAudioAggregateDeviceNameKey: "zoomakis-aygit", kAudioAggregateDeviceUIDKey: UUID().uuidString,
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
let hedef = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: 16000, channels: 1, interleaved: true)!
guard let cevirici = AVAudioConverter(from: bicim, to: hedef) else { hata("cevirici yok") }
let out = FileHandle.standardOutput
FileHandle.standardError.write("AKIS BASLADI pid=\(pid) \(Int(bicim.sampleRate)) Hz \(bicim.channelCount) kanal\n".data(using: .utf8)!)

var procID: AudioDeviceIOProcID?
let kuyruk = DispatchQueue(label: "zoomakis")
st = AudioDeviceCreateIOProcIDWithBlock(&procID, aygit, kuyruk) { _, girdi, _, _, _ in
    guard let tampon = AVAudioPCMBuffer(pcmFormat: bicim, bufferListNoCopy: girdi, deallocator: nil), tampon.frameLength > 0 else { return }
    let kap = AVAudioFrameCount(Double(tampon.frameLength) * 16000 / bicim.sampleRate) + 64
    guard let cikis = AVAudioPCMBuffer(pcmFormat: hedef, frameCapacity: kap) else { return }
    var verildi = false
    var e: NSError?
    cevirici.convert(to: cikis, error: &e) { _, durum in
        if verildi { durum.pointee = .noDataNow; return nil }
        verildi = true; durum.pointee = .haveData; return tampon
    }
    let n = Int(cikis.frameLength)
    if n > 0, let p = cikis.int16ChannelData?[0] {
        do { try out.write(contentsOf: Data(bytes: p, count: n * 2)) } catch { exit(0) }
    }
}
guard st == noErr, let procID else { hata("io proc yok: \(st)") }
st = AudioDeviceStart(aygit, procID)
guard st == noErr else { hata("baslamadi: \(st)") }
func kapat() {
    AudioDeviceStop(aygit, procID); AudioDeviceDestroyIOProcID(aygit, procID)
    AudioHardwareDestroyAggregateDevice(aygit); AudioHardwareDestroyProcessTap(tapID); exit(0)
}
signal(SIGINT, SIG_IGN); signal(SIGTERM, SIG_IGN); signal(SIGPIPE, SIG_IGN)
for sg in [SIGINT, SIGTERM] {
    let s = DispatchSource.makeSignalSource(signal: sg, queue: kuyruk); s.setEventHandler { kapat() }; s.resume(); _ = Unmanaged.passRetained(s)
}
dispatchMain()
