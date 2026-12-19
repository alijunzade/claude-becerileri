import Cocoa
// sec "<ad>" [--kuru] [--bas]      # wa-sira:muaf
// 12 Ara 2026: arama sonucundaki sohbet satırını OCR yerine erişilebilirlik (AX) ağacından bulur ve AXPress ile açar.
// Neden: OCR yolu (oku --bul) satırın TAMAMININ adla birebir eşleşmesini istiyordu. Uzun grup adı listede "…" ile
// kesilince ("Proje Ekibi 2026 Çalışma Grubu") eşleşme hiç tutmuyordu (çıkış 3). AX açıklaması adı kesmeden taşır.
// Eşleşme: önce TAM (aksansız, harf+rakam). Tam yoksa ve sorgu en az 8 harfse BAŞTAN eşleşme ("Proje.com") ya da
// iki+ kelimenin sırayla geçmesi ("Proje ekip"). Kısmi eşleşmede aday tek olmalı; tam ad basılır, çağıran onu kullanır.
// Yalnız sol listedeki, AXPress eylemi olan, satır boyutundaki (yükseklik 40-110) öğeler sayılır.
// Bölüm: "Sohbetler" başlığıyla sonraki bölüm başlığı arasında kalan satırlar önceliklidir (aynı grup "Gruplar" ya da
// "Mesajlar" altında da görünebilir). Sohbet içeriği BASILMAZ; yalnız seçilen satırın adı basılır.
// Çıkış: 0 bulundu (--bas ise basıldı) · 2 yok · 5 birden çok aday (adları basılmaz, yalnız sayı) · 1 WhatsApp yok
let a = CommandLine.arguments
guard a.count >= 2 else { print("kullanım: sec \"<ad>\" [--kuru|--bas]"); exit(1) }
func sade(_ x: String) -> String {
  let s = x.replacingOccurrences(of: "ı", with: "i").replacingOccurrences(of: "İ", with: "i").lowercased()
    .folding(options: [.diacriticInsensitive], locale: nil)
  return String(s.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) && $0.isASCII }.map(Character.init))
}
// 14 Ara 2026: okunmamış mesajı olan sohbetin satır etiketi "Ad, ‎N okunmamış mesaj" olur (rozet AX açıklamasına eklenir).
// Rozet ayrılmazsa tam eşleşme kırılıyor, seçici "AD: Ornek_Grup, 1 okunmamış mesaj" basıyor, ac.sh başlığı bu
// rozetli adla sınayınca çıkış 4. Rozet yalnız bu kalıpla (virgül + sayı + "okunmamış") ve yalnız sondan atılır.
// Ayrıca yön işaretleri (LRM/RLM, U+2066-2069) atılır.
func temiz(_ s: String) -> String {
  var x = s
  for k in ["\u{200E}", "\u{200F}", "\u{2066}", "\u{2067}", "\u{2068}", "\u{2069}"] { x = x.replacingOccurrences(of: k, with: "") }
  x = x.replacingOccurrences(of: ",\\s*\\d+\\s+(okunmamış|unread)[^,]*$", with: "", options: [.regularExpression, .caseInsensitive])
  return x.trimmingCharacters(in: .whitespacesAndNewlines)
}
// --tumu: sohbet listesi süzgeci "Tümü" değilse (ör. "Okunmamış" seçili kalmış) yalnız "Tümü" düğmesine AXPress.
// Süzgeç seçiliyken liste ve arama yalnız o kümeyi gösterir; okunan grup listeden düşer, arama onu bulamaz (14 Ara).
// Arama açıksa süzgeç düğmeleri görünmez: önce "Aramayı kapat" düğmesine AXPress. Başka hiçbir öğeye basılmaz.
// Çıkış 0 zaten Tümü ya da Tümü'ye çekildi · 2 süzgeç düğmeleri bulunamadı (çağıran sürer) · 3 basılamadı.
if a[1] == "--tumu" {
  guard let app0 = NSRunningApplication.runningApplications(withBundleIdentifier: "net.whatsapp.WhatsApp").first else { exit(1) }
  let ax0 = AXUIElementCreateApplication(app0.processIdentifier)
  func at0(_ e: AXUIElement, _ k: String) -> AnyObject? { var v: AnyObject?; AXUIElementCopyAttributeValue(e, k as CFString, &v); return v }
  guard let w0 = (at0(ax0, kAXWindowsAttribute) as? [AXUIElement])?.first else { exit(1) }
  func dugmeler() -> [String: AXUIElement] {
    var r: [String: AXUIElement] = [:]
    func g(_ e: AXUIElement, _ d: Int) {
      if d > 14 { return }
      if (at0(e, kAXRoleAttribute) as? String) == "AXButton" {
        let ds = temiz((at0(e, kAXDescriptionAttribute) as? String) ?? "")
        let ad = String(ds.split(separator: ",").first ?? "")
        if ["Tümü", "Okunmamış", "Favoriler", "Gruplar", "Aramayı kapat"].contains(ad) && r[ad] == nil { r[ad] = e }
      }
      for c in (at0(e, kAXChildrenAttribute) as? [AXUIElement]) ?? [] { g(c, d+1) }
    }
    g(w0, 0); return r
  }
  var d = dugmeler()
  if d["Tümü"] == nil, let k = d["Aramayı kapat"] { AXUIElementPerformAction(k, kAXPressAction as CFString); usleep(700_000); d = dugmeler() }
  guard let t = d["Tümü"] else { print("SÜZGEÇ YOK"); exit(2) }
  if (at0(t, "AXSelected") as? Bool) == true || (at0(t, "AXSelected") as? Int) == 1 { print("SÜZGEÇ: Tümü"); exit(0) }
  let once = d.filter { $0.key != "Tümü" && $0.key != "Aramayı kapat" && ((at0($0.value, "AXSelected") as? Int) == 1) }.map { $0.key }.first ?? "?"
  guard AXUIElementPerformAction(t, kAXPressAction as CFString) == .success else { print("SÜZGEÇ: \(once), Tümü'ye basılamadı"); exit(3) }
  usleep(500_000); print("SÜZGEÇ: \(once) -> Tümü"); exit(0)
}
let H = sade(a[1])
guard !H.isEmpty else { exit(2) }
let bolumAdlari = ["sohbetler", "mesajlar", "kisiler", "gruplar", "ortakgruplar", "medya", "baglantilar", "belgeler", "kanallar", "topluluklar"]
guard let app = NSRunningApplication.runningApplications(withBundleIdentifier: "net.whatsapp.WhatsApp").first else { print("WhatsApp açık değil"); exit(1) }
let ax = AXUIElementCreateApplication(app.processIdentifier)
func at(_ e: AXUIElement, _ k: String) -> AnyObject? { var v: AnyObject?; AXUIElementCopyAttributeValue(e, k as CFString, &v); return v }
func konum(_ e: AXUIElement) -> CGPoint { var p = CGPoint.zero; if let v = at(e, kAXPositionAttribute) { AXValueGetValue(v as! AXValue, .cgPoint, &p) }; return p }
func boyut(_ e: AXUIElement) -> CGSize { var s = CGSize.zero; if let v = at(e, kAXSizeAttribute) { AXValueGetValue(v as! AXValue, .cgSize, &s) }; return s }
func basilir(_ e: AXUIElement) -> Bool { var x: CFArray?; AXUIElementCopyActionNames(e, &x); return ((x as? [String]) ?? []).contains("AXPress") }
guard let w = (at(ax, kAXWindowsAttribute) as? [AXUIElement])?.first else { print("pencere yok"); exit(1) }
// Sağ sohbet panelinin sol kenarı: yazma kutusunun (AXTextArea) x'i; yoksa pencere genişliğinin %55'i
var sinir = konum(w).x + boyut(w).width * 0.55
func kutuBul(_ e: AXUIElement, _ d: Int) -> AXUIElement? {
  if d > 40 { return nil }
  if (at(e, kAXRoleAttribute) as? String) == "AXTextArea" { return e }
  for c in (at(e, kAXChildrenAttribute) as? [AXUIElement]) ?? [] { if let k = kutuBul(c, d+1) { return k } }
  return nil
}
if let k = kutuBul(w, 0) { sinir = min(sinir, konum(k).x - 5) }
struct Aday { let e: AXUIElement; let y: CGFloat; let ad: String; let tam: Bool }
// Kelime eşleşmesi: sorgunun her kelimesi (en az 3 harf) addaki sırayla geçiyorsa ("Proje ekip" -> "Proje Ekibi 2026 Çalışma Grubu")
let kelimeler = a[1].split(whereSeparator: { $0 == " " || $0 == "/" || $0 == "." || $0 == "," }).map { sade(String($0)) }.filter { $0.count >= 3 }
func kelimeTutar(_ t: String) -> Bool {
  guard kelimeler.count >= 2, H.count >= 8 else { return false }
  var kalan = Substring(t)
  for k in kelimeler { guard let r = kalan.range(of: k) else { return false }; kalan = kalan[r.upperBound...] }
  return true
}
var adaylar: [Aday] = [], basliklar: [(y: CGFloat, ad: String)] = []
func gez(_ e: AXUIElement, _ d: Int) {
  if d > 60 { return }
  let p = konum(e), s = boyut(e)
  if p.x < sinir {
    let ds = temiz((at(e, kAXDescriptionAttribute) as? String) ?? "")
    let t = sade(ds)
    // 14 Ara 2026: soldaki gezinme sütunundaki (x<100) "Topluluklar", "Medya" gibi düğmeler bölüm başlığı sayılmaz;
    // sayılınca "Sohbetler" bölümünün alt sınırını yanlışlıkla yukarı çekiyordu (gözlenen: Medya y222).
    if bolumAdlari.contains(t) && s.height < 45 { if p.x >= 100 { basliklar.append((p.y, t)) } }
    else if !t.isEmpty && s.height >= 40 && s.height <= 110 && basilir(e) {
      if t == H { adaylar.append(Aday(e: e, y: p.y, ad: ds, tam: true)) }
      else if (H.count >= 8 && t.hasPrefix(H)) || kelimeTutar(t) { adaylar.append(Aday(e: e, y: p.y, ad: ds, tam: false)) }
    }
  }
  for c in (at(e, kAXChildrenAttribute) as? [AXUIElement]) ?? [] { gez(c, d+1) }
}
gez(w, 0)
// "Mesajlar" bölümü sohbet değil mesaj sonucudur (açıklaması mesaj metnini taşır): o başlığın altı hiç aday olmaz.
// 14 Ara 2026: bu süzgeç önceden seçimden SONRA uygulanıyordu, yalnız çoklu ad sayımını etkiliyordu; artık seçimden önce.
if let m = basliklar.filter({ $0.ad == "mesajlar" }).map({ $0.y }).min() { adaylar = adaylar.filter { $0.y < m } }
// Tam eşleşme varsa baştan eşleşmeler hiç sayılmaz
var secim = adaylar.contains { $0.tam } ? adaylar.filter { $0.tam } : adaylar
// "Sohbetler" bölümü varsa (arama sonucu) önce o bölüm. Pencere üst başlığı ("Sohbetler" paneli başlığı) da bu adı
// taşır; bölümü, altındaki ilk başka başlığa kadar alırız, bu yüzden üst başlıkla karışması zararsız.
let sb = basliklar.filter { $0.ad == "sohbetler" }.map { $0.y }.max()
if let u = sb {
  let alt = basliklar.filter { $0.y > u && $0.ad != "sohbetler" }.map { $0.y }.min() ?? .greatestFiniteMagnitude
  let bolumde = secim.filter { $0.y > u && $0.y < alt }
  if !bolumde.isEmpty { secim = bolumde }
}
// 13 Ara 2026 (ikinci görüş): kısmi eşleşmede bölüm süzgeci güven vermez. Bütün listede FARKLI tam ad sayılır; birden
// çoksa ("proje.com" -> iki ayrı Proje sohbeti) dur. Aynı grubun Sohbetler + Gruplar'daki iki satırı tek ad sayılır.
if !adaylar.contains(where: { $0.tam }) && Set(adaylar.map { sade($0.ad) }).count > 1 {
  print("COK:\(Set(adaylar.map { sade($0.ad) }).count)"); exit(5)
}
// Aynı satır AX'te iç içe iki öğe olarak görünebilir: y farkı 20'den az olanlar tek sayılır (satır yüksekliği en az 40; 15 Ara 2026'da 10 px fark "COK:2" verdi, eski eşik 5)
// 16 Ara 2026 (kullanıcı: "iki ayrı yok, biri sohbetlerde biri mesajlarda, normal bu"): aynı sohbetin iki satırı liste yerleşirken
// üst üste biniyor (ölçüm: y186 ve y220, yükseklik 68). Satır yüksekliğinin %60'ından yakın satırlar tek sohbettir. Gerçekten
// aynı adlı iki ayrı sohbet en az bir satır yüksekliği arayla durur, orada çıkış 5 sürer (yanlış kişiye mesaj gitmesin).
var tekil: [Aday] = []
for c in secim.sorted(by: { $0.y < $1.y }) where !tekil.contains(where: { abs($0.y - c.y) < max(20, boyut(c.e).height * 0.6) }) { tekil.append(c) }
if tekil.isEmpty { exit(2) }
if tekil.count > 1 { print("COK:\(tekil.count)"); exit(5) }
let c = tekil[0]
guard !sade(c.ad).isEmpty else { exit(2) }
print("AD: \(c.ad)")
if a.contains("--bas") {
  AXUIElementPerformAction(c.e, "AXScrollToVisible" as CFString)
  exit(AXUIElementPerformAction(c.e, kAXPressAction as CFString) == .success ? 0 : 3)
}
exit(0)
