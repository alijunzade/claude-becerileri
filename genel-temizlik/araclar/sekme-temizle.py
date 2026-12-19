#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
sekme-temizle.py --- Chrome'daki birikmiş sekmeleri kapatır (haftalık temizlik).

Genel temizlik becerisinin Chrome sekme ayağı.

NEYE DOKUNMAZ:
  1. Her pencerenin AKTİF sekmesi.
  2. ~/.config/genel-temizlik/sekme-koru.txt içindeki URL parçaları.
  3. Sabit koruma: claude.ai, WhatsApp,
     Zoom, Meet, Gmail, Takvim, localhost.
Chrome.un kendisi hiçbir zaman kapatılmaz.

GERİ ALINABİLİR: kapatılan her sekme ~/.config/genel-temizlik/chrome-yedek/ altında
tıklanabilir bir HTML'e yazılır.

Kullanım:
  sekme-temizle.py --say      # kapatılabilir sekme sayısı (stdout: sayı)
  sekme-temizle.py --kuru     # liste, dokunmaz
  sekme-temizle.py            # kapatır
"""
import html
import os
import subprocess
import sys
import time

EV = os.path.expanduser("~")
KORU_DOSYA = f"{EV}/.config/genel-temizlik/sekme-koru.txt"
YEDEK_D = f"{EV}/.config/genel-temizlik/chrome-yedek"
SABIT_KORU = [
    "claude.ai", "claude.com", "web.whatsapp.com", "zoom.us", "meet.google.com",
    "mail.google.com", "calendar.google.com",
    "localhost", "127.0.0.1",
]

# "tab" kelimesi tell blogunda sekme sinifina cozumlenir; ayirici disarida.
LISTE_AS = '''
set TB to character id 9
tell application "Google Chrome"
  set cikti to ""
  repeat with w in windows
    set aktif to active tab index of w
    set tn to 0
    repeat with t in tabs of w
      set tn to tn + 1
      try
        set a to "0"
        if tn = aktif then set a to "1"
        set cikti to cikti & (id of w) & TB & (id of t) & TB & a & TB & (URL of t) & TB & (title of t) & linefeed
      end try
    end repeat
  end repeat
  return cikti
end tell
'''


def osa(betik):
    r = subprocess.run(["osascript", "-"], input=betik, capture_output=True,
                       text=True, timeout=60)
    if r.returncode != 0 or r.stderr.strip():
        raise RuntimeError(r.stderr.strip() or "osascript %d" % r.returncode)
    return r.stdout


def koru_listesi():
    k = list(SABIT_KORU)
    try:
        for s in open(KORU_DOSYA, encoding="utf-8"):
            s = s.strip()
            if s and not s.startswith("#"):
                k.append(s)
    except OSError:
        pass
    return k


def adaylar():
    if subprocess.run(["pgrep", "-x", "Google Chrome"],
                      capture_output=True).returncode != 0:
        return []
    koru = koru_listesi()
    out = []
    for satir in osa(LISTE_AS).splitlines():
        p = satir.split("\t", 4)
        if len(p) < 5:
            continue
        wid, tid, aktif, url, baslik = p
        if aktif == "1" or any(k in url for k in koru):
            continue
        out.append((wid, tid, url, baslik))
    return out


def main():
    kip = sys.argv[1] if len(sys.argv) > 1 else ""
    try:
        liste = adaylar()
    except Exception as e:                                  # noqa: BLE001
        # "Chrome ile konusulamadi" ile "sekme yok" ayni sey degil.
        print("HATA: Chrome ile konuşulamadı: %s" % e, file=sys.stderr)
        return 1
    if kip == "--say":
        print(len(liste))
        return 0
    if kip == "--kuru":
        for _, _, url, baslik in liste:
            print("%s  |  %s" % (baslik[:60], url[:100]))
        print("%d sekme kapatılırdı." % len(liste))
        return 0
    if not liste:
        print("0")
        return 0
    os.makedirs(YEDEK_D, exist_ok=True)
    yedek = os.path.join(YEDEK_D, "temizlik-%s.html" % time.strftime("%Y%m%d-%H%M"))
    with open(yedek, "w", encoding="utf-8") as f:
        f.write("<meta charset=utf-8><h3>Genel temizlikte kapatılan sekmeler</h3><ul>\n")
        for _, _, url, baslik in liste:
            f.write('<li><a href="%s">%s</a></li>\n'
                    % (html.escape(url, True), html.escape(baslik or url)))
        f.write("</ul>\n")
    kapandi = 0
    for wid, tid, _, _ in liste:
        try:
            # "close (every tab of ... whose id is N)" -1719 veriyor ;
            # pencereye girip ilk eşleşen sekme kapatılır.
            osa('tell application "Google Chrome" to tell window id %s to '
                'close (first tab whose id is %s)' % (int(wid), int(tid)))
            kapandi += 1
        except Exception:                                   # noqa: BLE001
            pass
    print(kapandi)
    print("YEDEK=%s" % yedek, file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
