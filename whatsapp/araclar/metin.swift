import Cocoa
// metin [--son N] [--baslik] [--kutu]   # wa-sira:muaf
// WhatsApp masaüstünün AÇIK SOHBET panelini erişilebilirlik (AX) ağacından düz metin basar. Ekran görüntüsü/OCR yok.
// Kapsam (ikinci görüş 2 Kas): önce yazma kutusu (AXTextArea) bulunur; yalnız onun sohbet paneli kapsayıcısı gezilir.
// İlk aramada yalnız rol okunur, hiçbir metin özniteliği okunmaz; sol sohbet listesinin metni hiç istenmez.
// Kapsayıcı bulunamazsa çıkış 3 (dur). Çıktı: "zaman Gönderen: metin"; ">> " = kullanıcı. Ayraçlar N'e sayılmaz.
let a = CommandLine.arguments
// --odak: klavye odağındaki öğenin rolü (AXTextField = arama kutusu, AXTextArea = mesaj kutusu)
if a.contains("--odak") {
  guard let app0 = NSRunningApplication.runningApplications(withBundleIdentifier: "net.whatsapp.WhatsApp").first else { exit(1) }
  var v: AnyObject?; AXUIElementCopyAttributeValue(AXUIElementCreateApplication(app0.processIdentifier), kAXFocusedUIElementAttribute as CFString, &v)
  var r: AnyObject?; if let e = v { AXUIElementCopyAttributeValue(e as! AXUIElement, kAXRoleAttribute as CFString, &r) }
  print((r as? String) ?? "yok"); exit(0)
}
var son = 25; if let i = a.firstIndex(of: "--son"), i+1 < a.count { son = Int(a[i+1]) ?? 25 }
guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: "net.whatsapp.WhatsApp").first else { print("WhatsApp açık değil"); exit(1) }
let ax = AXUIElementCreateApplication(app.processIdentifier)
func at(_ e: AXUIElement, _ k: String) -> AnyObject? { var v: AnyObject?; AXUIElementCopyAttributeValue(e, k as CFString, &v); return v }
func konum(_ e: AXUIElement) -> CGPoint { var p = CGPoint.zero; if let v = at(e, kAXPositionAttribute) { AXValueGetValue(v as! AXValue, .cgPoint, &p) }; return p }
func boyut(_ e: AXUIElement) -> CGSize { var s = CGSize.zero; if let v = at(e, kAXSizeAttribute) { AXValueGetValue(v as! AXValue, .cgSize, &s) }; return s }
func temiz(_ s: String) -> String { s.replacingOccurrences(of: "\u{200E}", with: "").replacingOccurrences(of: "\u{200F}", with: "").trimmingCharacters(in: .whitespacesAndNewlines) }
guard let w = (at(ax, kAXWindowsAttribute) as? [AXUIElement])?.first else { print("pencere yok"); exit(1) }
let wx = konum(w).x, ww = boyut(w).width
// 1) Yazma kutusunu yalnız rolle bul
var yol: [AXUIElement] = [], kutuYolu: [AXUIElement]? = nil
func bul(_ e: AXUIElement, _ d: Int) {
  if kutuYolu != nil || d > 40 { return }
  yol.append(e); defer { yol.removeLast() }
  if (at(e, kAXRoleAttribute) as? String) == "AXTextArea" { kutuYolu = yol; return }
  for c in (at(e, kAXChildrenAttribute) as? [AXUIElement]) ?? [] { bul(c, d+1) }
}
bul(w, 0)
guard let ky = kutuYolu, let kutuE = ky.last else { print("SOHBET PANELİ YOK (açık sohbet yok)"); exit(3) }
// 2) Panel = kutunun, pencerenin sol kenarından belirgin uzakta başlayan EN ÜST atası (tam genişlik kapsayıcıya çıkılmaz)
var panel: AXUIElement? = nil
for e in ky.dropLast().reversed() {
  let p = konum(e), s = boyut(e)
  if p.x > wx + 150 && s.width < ww * 0.9 { panel = e } else if panel != nil { break }
}
guard let P = panel else { print("PANEL KAPSAYICISI BULUNAMADI: dur"); exit(3) }
let px = konum(P).x
var kutu = temiz((at(kutuE, kAXValueAttribute) as? String) ?? "")
var baslik = ""
var ogeler: [(y: CGFloat, s: String)] = []
func gez(_ e: AXUIElement, _ d: Int) {
  if d > 60 { return }
  let rol = (at(e, kAXRoleAttribute) as? String) ?? ""
  let p = konum(e)
  if rol == "AXButton" && baslik.isEmpty && p.y < konum(P).y + 40 && p.x < px + 100 {
    baslik = temiz((at(e, kAXDescriptionAttribute) as? String) ?? "")
  } else if rol == "AXStaticText" || rol == "AXHeading" {
    let ds = temiz((at(e, kAXDescriptionAttribute) as? String) ?? "")
    if !ds.isEmpty { ogeler.append((p.y, ds)) }
  }
  for c in (at(e, kAXChildrenAttribute) as? [AXUIElement]) ?? [] { gez(c, d+1) }
}
gez(P, 0)
// --bas <dosya>: kutu metni dosyayla birebirse panelin "Gönder" düğmesine AXPress (klavye yok, 2 Kas).
// Kontrol ile basış aynı süreçte, aralarında tuş vuruşu yok. Çıkış 0 basıldı · 6 kutu farklı · 10 düğme yok.
if let i = a.firstIndex(of: "--bas"), i+1 < a.count {
  let bek = ((try? String(contentsOfFile: a[i+1], encoding: .utf8)) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
  let simdi = temiz((at(kutuE, kAXValueAttribute) as? String) ?? "").replacingOccurrences(of: "\r", with: "\n")
  guard !bek.isEmpty, simdi == bek else { print("KUTU FARKLI: basılmadı"); exit(6) }
  var dugme: AXUIElement? = nil
  func ara(_ e: AXUIElement, _ d: Int) {
    if dugme != nil || d > 60 { return }
    if (at(e, kAXRoleAttribute) as? String) == "AXButton",
       temiz((at(e, kAXDescriptionAttribute) as? String) ?? "") == "Gönder" { dugme = e; return }
    for c in (at(e, kAXChildrenAttribute) as? [AXUIElement]) ?? [] { ara(c, d+1) }
  }
  ara(P, 0)
  guard let g = dugme else {
    var adlar: [String] = []
    func topla(_ e: AXUIElement) { if (at(e, kAXRoleAttribute) as? String) == "AXButton", konum(e).y > konum(kutuE).y - 30 { adlar.append(temiz((at(e, kAXDescriptionAttribute) as? String) ?? "")) }; for c in (at(e, kAXChildrenAttribute) as? [AXUIElement]) ?? [] { topla(c) } }
    topla(P); print("GÖNDER DÜĞMESİ YOK; alttaki düğmeler: \(adlar)"); exit(10)
  }
  exit(AXUIElementPerformAction(g, kAXPressAction as CFString) == .success ? 0 : 10)
}
if a.contains("--baslik") { print(baslik); exit(baslik.isEmpty ? 2 : 0) }
if a.contains("--kutu") { print(kutu); exit(0) }
let saatRe = try! NSRegularExpression(pattern: "\\d{1,2}:\\d{2}$")
func saatMi(_ s: String) -> Bool { saatRe.firstMatch(in: s, range: NSRange(s.startIndex..., in: s)) != nil }
enum Satir { case ayrac(String), mesaj(String), bilinmez(String) }
var satirlar: [Satir] = []
for o in ogeler.sorted(by: { $0.y < $1.y }) {   // metne göre tekilleştirme YOK: aynı içerikli iki mesaj ikisi de kalır
  let p = o.s.components(separatedBy: ", ")
  if p.count >= 3, let ti = p.lastIndex(where: { saatMi(temiz($0)) }), ti >= 2 {
    let kim = temiz(p[0]); let govde = p[1..<ti].map(temiz).joined(separator: ", "); let zaman = temiz(p[ti])
    satirlar.append(.mesaj(kim == "Mesajınız" ? ">> \(zaman) \(govde)" : "\(zaman) \(kim): \(govde)"))
  } else if p.count == 1 && o.s.count < 25 && !o.s.contains(":") {
    satirlar.append(.ayrac(o.s))
  } else {
    satirlar.append(.bilinmez(o.s))
  }
}
// son N MESAJ (ayraçlar sayılmaz)
var say = 0, bas = satirlar.count
for (i, s) in satirlar.enumerated().reversed() { if case .mesaj = s { say += 1 }; if case .bilinmez = s { say += 1 }; bas = i; if say >= son { break } }
let toplam = satirlar.filter { if case .ayrac = $0 { return false }; return true }.count
print("BAŞLIK: \(baslik)")
print("YÜKLÜ: \(toplam) öğe; gösterilen son \(min(son, toplam)). Daha eskisi WhatsApp'ta yüklenmemiş olabilir (kaydırınca gelir).")
for s in satirlar[bas...] {
  switch s { case .ayrac(let t): print("--- \(t) ---"); case .mesaj(let t): print(t); case .bilinmez(let t): print("?? AYRIŞTIRILAMADI: \(t)") }
}
if !kutu.isEmpty && kutu != "Mesaj yazın" { print("KUTU: \(kutu)") }
