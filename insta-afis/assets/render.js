/**
 * Instagram carousel render + otomatik kalite kontrolü.
 *
 * Kullanım:  node render.js [kaynak.html] [slaytSayisi]
 * Varsayılan: sablon.html, 5 slayt
 *
 * Üretir:
 *   out/afis-N.png    : 2160x2160 (deviceScaleFactor 2), Instagram'a yüklenmeye hazır
 *   out/feed-test.png  : hepsi 350px'e küçültülüp yan yana: mobil okunabilirlik testi
 *
 * Konsola basar:
 *   bad : içeriği taşan kutular (boşsa sorun yok)
 *   free: gövdede kullanılmayan dikey alan (px). 300+ ise içerik az ya da punto küçük.
 */
const { chromium } = require('playwright');
const path = require('path');
const fs = require('fs');

const SRC = path.resolve(process.argv[2] || 'sablon.html');
const COUNT = parseInt(process.argv[3] || '5', 10);
const OUT = path.resolve('out');

(async () => {
  if (!fs.existsSync(OUT)) fs.mkdirSync(OUT, { recursive: true });

  const browser = await chromium.launch();
  const page = await browser.newPage({
    viewport: { width: 1200, height: 1200 },
    deviceScaleFactor: 2,          // metin keskinliği; grain frekansını buna göre ayarla
  });

  await page.goto('file://' + SRC);
  await page.evaluate(() => document.fonts.ready);   // font yüklenmeden çekme
  await page.waitForTimeout(1200);

  for (let i = 1; i <= COUNT; i++) {
    const el = await page.$('#s' + i);
    if (!el) { console.log(i, 'BULUNAMADI (#s' + i + ')'); continue; }

    await el.screenshot({ path: path.join(OUT, `afis-${i}.png`) });

    const report = await el.evaluate((n) => {
      const bad = [];
      // Tolerans 16px: serif fontların descender'ı scrollHeight'ı birkaç px şişirir,
      // bu yanlış pozitiftir. Gerçek taşmalar çok daha büyük olur.
      const TOL = 16;
      n.querySelectorAll('.body,.items,.item,.hd,.grid,.perks,.cta,h1,h2').forEach((c) => {
        if (c.scrollHeight - c.clientHeight > TOL || c.scrollWidth - c.clientWidth > TOL) {
          bad.push((c.className || c.tagName) + ' +' + (c.scrollHeight - c.clientHeight));
        }
      });
      const body = n.querySelector('.body');
      const used = body ? [...body.children].reduce((s, c) => s + c.offsetHeight, 0) : 0;
      return { bad, free: body ? body.clientHeight - used : null };
    });

    console.log(i, JSON.stringify(report));
  }

  await browser.close();

  // ---- feed testi: Instagram akışında görsel ~350px görünür ----
  try {
    const sharp = require('sharp');
    const thumbs = [];
    for (let i = 1; i <= COUNT; i++) {
      const p = path.join(OUT, `afis-${i}.png`);
      if (fs.existsSync(p)) thumbs.push(await sharp(p).resize(350, 350).toBuffer());
    }
    if (thumbs.length) {
      await sharp({
        create: { width: 350 * thumbs.length + 10 * (thumbs.length - 1), height: 350, channels: 3, background: '#181818' },
      })
        .composite(thumbs.map((b, i) => ({ input: b, left: i * 360, top: 0 })))
        .png()
        .toFile(path.join(OUT, 'feed-test.png'));
      console.log('feed-test.png hazir: okuyamadigin her seyi buyut');
    }
  } catch (e) {
    // sharp yoksa Python/PIL ile aynısını yapabilirsin:
    console.log('feed testi atlandi (sharp yok). Alternatif:');
    console.log("  python3 -c \"from PIL import Image; [Image.open(f'out/afis-{i}.png').resize((350,350)).save(f'out/feed-{i}.png') for i in range(1,%d)]\"", COUNT + 1);
  }
})();
