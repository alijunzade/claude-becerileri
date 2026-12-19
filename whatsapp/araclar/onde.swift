// onde X Y [--liste]   (15 Kas 2026) Ekran noktasındaki EN ÜST görünür pencerenin sahibini basar.
// CGWindowListCopyWindowInfo önden arkaya sıralı döner; menü çubuğu/Dock gibi layer>=20 ve negatif katman olanlar ve
// tam saydam (alpha 0) pencereler atlanır. Çıkış: 0 sahip yazıldı · 1 kullanım · 2 noktada pencere yok.
// --liste: noktadaki tüm pencereleri (sahip, layer, alpha, sınır) önden arkaya basar (teşhis için).
import CoreGraphics
import Foundation
let a = CommandLine.arguments
guard a.count >= 3, let x = Double(a[1]), let y = Double(a[2]) else { print("kullanım: onde X Y [--liste]"); exit(1) }
let liste = a.contains("--liste")
let p = CGPoint(x: x, y: y)
let info = (CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]]) ?? []
var bulundu = false
for w in info {
  guard let bd = w[kCGWindowBounds as String] as? NSDictionary, let r = CGRect(dictionaryRepresentation: bd) else { continue }
  let layer = w[kCGWindowLayer as String] as? Int ?? 0
  let alpha = w[kCGWindowAlpha as String] as? Double ?? 1
  let sahip = w[kCGWindowOwnerName as String] as? String ?? "?"
  guard r.contains(p) else { continue }
  if liste { print("\(sahip)\tlayer=\(layer)\talpha=\(alpha)\t\(Int(r.minX)),\(Int(r.minY)) \(Int(r.width))x\(Int(r.height))"); continue }
  if layer >= 20 || layer < 0 || alpha < 0.05 { continue }   // Dock (20) tüm ekranı saran görünmez pencere tutuyor
  print(sahip); bulundu = true; break
}
if !liste && !bulundu { exit(2) }
