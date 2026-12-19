#!/usr/bin/env python3
"""Canlı Türkçe altyazı: zoomakis (16k mono int16, stdin) -> parçala -> whisper-server -> Türkçeye çevir -> perde (stdout satırı)."""
import sys, io, json, time, wave, uuid, threading, queue, urllib.request, urllib.parse
import numpy as np

SUNUCU = "http://127.0.0.1:8178/inference"
SR, CER = 16000, 1600              # 100 ms çerçeve
ESIK = float(sys.argv[1]) if len(sys.argv) > 1 else 0.006
KAYIT = open(sys.argv[2], "a", encoding="utf-8") if len(sys.argv) > 2 else None

def log(*a): print(*a, file=sys.stderr, flush=True)

def wav_bayt(pcm):
    b = io.BytesIO()
    with wave.open(b, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    return b.getvalue()

def whisper(pcm):
    sinir = uuid.uuid4().hex
    alanlar = {"language": "en", "response_format": "verbose_json", "temperature": "0.0", "no_context": "true"}
    govde = b""
    for k, v in alanlar.items():
        govde += f"--{sinir}\r\nContent-Disposition: form-data; name=\"{k}\"\r\n\r\n{v}\r\n".encode()
    govde += f"--{sinir}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"a.wav\"\r\nContent-Type: audio/wav\r\n\r\n".encode()
    govde += wav_bayt(pcm) + f"\r\n--{sinir}--\r\n".encode()
    r = urllib.request.Request(SUNUCU, data=govde, headers={"Content-Type": f"multipart/form-data; boundary={sinir}"})
    j = json.loads(urllib.request.urlopen(r, timeout=30).read())
    return j.get("text", "").strip(), j.get("language", "")

def cevir(metin):
    u = "https://clients5.google.com/translate_a/t?client=dict-chrome-ex&sl=en&tl=tr&q=" + urllib.parse.quote(metin)
    j = json.loads(urllib.request.urlopen(u, timeout=8).read())
    r = j[0]
    return (r if isinstance(r, str) else r[0]), "en"

COP = {"", "[BLANK_AUDIO]", "Thank you.", "Thanks for watching!", "you", "Altyazı M.K.", "(music)", "[Music]"}

is_kuyrugu = queue.Queue()
def isci():
    while True:
        pcm = is_kuyrugu.get()
        try:
            t0 = time.time(); metin, dil = whisper(pcm); metin = " ".join(metin.split())
            if metin in COP or metin.startswith("[") or len(metin) < 2: continue
            if False: tr = metin
            else:
                try: tr, _ = cevir(metin)
                except Exception as e: log("ceviri hatasi", e); tr = metin
            print(f"{tr}\t{metin}" if tr != metin else tr, flush=True)
            if KAYIT: KAYIT.write(f"{time.strftime('%H:%M:%S')}\t{dil}\t{metin}\t{tr}\n"); KAYIT.flush()
            log(f"[{time.time()-t0:.1f}s {dil}] {tr}")
        except Exception as e:
            log("hata", e)
threading.Thread(target=isci, daemon=True).start()

tampon, konusma, sessiz = [], False, 0
import select, os
girdi = sys.stdin.buffer; fd = girdi.fileno()
while True:
    r, _, _ = select.select([fd], [], [], 4.0)
    if not r: log("ses akisi durdu, yeniden baslatiliyor"); os._exit(3)
    b = os.read(fd, CER * 2)
    if not b: break
    while len(b) < CER * 2:
        r, _, _ = select.select([fd], [], [], 4.0)
        if not r: log("ses akisi durdu"); os._exit(3)
        e = os.read(fd, CER * 2 - len(b))
        if not e: break
        b += e
    if len(b) < CER * 2: break
    c = np.frombuffer(b, dtype=np.int16)
    rms = np.sqrt(np.mean((c.astype(np.float32) / 32768) ** 2))
    ses = rms > ESIK
    if ses: konusma, sessiz = True, 0
    elif konusma: sessiz += 1
    if konusma: tampon.append(c)
    uz = len(tampon) / 10.0
    if konusma and ((sessiz >= 5 and uz >= 1.2) or uz >= 6.0):
        pcm = np.concatenate(tampon)
        while is_kuyrugu.qsize() > 0:  # geride kaldıysak eskiyi at
            try: is_kuyrugu.get_nowait()
            except queue.Empty: pass
        is_kuyrugu.put(pcm)
        tampon, konusma, sessiz = [], False, 0
    elif konusma and sessiz >= 5:
        tampon, konusma, sessiz = [], False, 0
