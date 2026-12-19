import Foundation
import Vision
import AppKit
// oku <png>                  -> yazıyı satır satır basar (">>" = sağdaki balon, kullanıcı)
// oku <png> --bul "<metin>"  -> metni içeren ilk satırın merkezini görüntü pikseli olarak "x y" basar; yoksa çıkış 2
let a = CommandLine.arguments
// OCR ı/i, ş/s gibi harfleri karıştırır: karşılaştırma aksansız ve küçük harfle
func sade(_ x: String) -> String {
    x.lowercased(with: Locale(identifier: "tr")).folding(options: [.diacriticInsensitive], locale: nil)
     .replacingOccurrences(of: "ı", with: "i").replacingOccurrences(of: " ", with: "")
}
guard let img = NSImage(contentsOfFile: a[1]),
      let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { exit(1) }
let istek = VNRecognizeTextRequest()
istek.recognitionLevel = .accurate
istek.recognitionLanguages = ["tr-TR", "en-US"]
istek.usesLanguageCorrection = true
try VNImageRequestHandler(cgImage: cg).perform([istek])
let sonuc = (istek.results ?? []).sorted { $0.boundingBox.maxY > $1.boundingBox.maxY }
// --bul: TAM eşleşme (satırın tamamı = aranan). Önizleme satırları ("Siz: ...") elenir.
// Birden çok tam eşleşme varsa çıkış 5 (hangi sohbet belli değil, dur).
if a.count >= 4 && a[2] == "--bul" {
    let aranan = sade(a[3])
    // Yalnız "Sohbetler" bölümü: o başlıkla bir sonraki bölüm başlığı (Mesajlar/Medya/Kişiler...) arası.
    // Aynı grup "Mesajlar" altında da adıyla görünür; o satırlar sayılmaz.
    let bolumler = ["mesajlar", "medya", "kisiler", "gruplar", "ortakgruplar", "baglantilar"]
    var ust: CGFloat = 2, alt: CGFloat = -1
    if let h = sonuc.first(where: { sade($0.topCandidates(1).first?.string ?? "") == "sohbetler" }) {
        ust = h.boundingBox.minY
        if let n = sonuc.first(where: { $0.boundingBox.maxY < ust && bolumler.contains(sade($0.topCandidates(1).first?.string ?? "")) }) {
            alt = n.boundingBox.maxY
        }
    }
    var bulunan: [VNRecognizedTextObservation] = []
    for r in sonuc {
        guard let t0 = r.topCandidates(1).first?.string else { continue }
        let y = r.boundingBox.midY
        // OCR adı ve saati tek satırda okuyabiliyor ("Ad 08:43", 2 Kas 2026): sondaki saat/gün atılır
        let t1 = t0.replacingOccurrences(of: "\\s+(\\d{1,2}[:.]\\d{2}|Dün|Dun|Pazartesi|Salı|Çarşamba|Perşembe|Cuma|Cumartesi|Pazar|\\d{1,2}[./]\\d{1,2}[./]\\d{2,4})$", with: "", options: .regularExpression)
        if (sade(t0) == aranan || sade(t1) == aranan) && y < ust && y > alt { bulunan.append(r) }
    }
    if bulunan.isEmpty { exit(2) }
    // 24 Kas 2026: WA_ILK=1 ise aynı adlı birden çok sonuçta EN ÜSTTEKİ seçilir (yalnız kullanıcı "en üsttekine" deyince).
    if bulunan.count > 1 && ProcessInfo.processInfo.environment["WA_ILK"] != "1" { print("COK:\(bulunan.count)"); exit(5) }
    let b = bulunan.max(by: { $0.boundingBox.midY < $1.boundingBox.midY })!.boundingBox
    print(Int(b.midX * CGFloat(cg.width)), Int((1 - b.midY) * CGFloat(cg.height)))
    exit(0)
}
for r in sonuc {
    guard let t = r.topCandidates(1).first?.string else { continue }
    print(r.boundingBox.minX > 0.3 ? "  >> \(t)" : t)
}
