#!/usr/bin/env bash
# iterm-bos-sekme.sh --- iTerm2'de hiçbir program koşmayan (yalnız kabuk duran)
# sekmeleri kapatır. Genel temizliğin iTerm ayağı.
#
# Boş sayılması için: sekmenin tty'sinde zsh/bash/login dışında süreç yok.
# Kapatma döngüyle yapılır: AppleScript'te sekme kapatınca liste kayar,
# tek tur hepsini yakalamaz.
#
# Kullanım:  iterm-bos-sekme.sh --kuru   # sayar
#            iterm-bos-sekme.sh          # kapatır, kapatılan sayıyı basar
set -u
pgrep -x iTerm2 >/dev/null || { echo 0; exit 0; }

bos_ttyler() {
  osascript -e 'tell application "iTerm2"
    set o to ""
    repeat with w in windows
      repeat with t in tabs of w
        set o to o & (tty of current session of t) & linefeed
      end repeat
    end repeat
    return o
  end tell' 2>/dev/null | while read -r tt; do
    [ -n "$tt" ] || continue
    p="$(ps -t "${tt#/dev/}" -o comm= 2>/dev/null | grep -vE '^-?(zsh|bash)$|login$')"
    [ -z "$p" ] && echo "$tt"
  done
}

LISTE="$(bos_ttyler)"
N="$(printf '%s' "$LISTE" | grep -c . || true)"
[ "${1:-}" = "--kuru" ] && { echo "$N"; exit 0; }
[ "$N" -gt 0 ] || { echo 0; exit 0; }

KAPANDI=0
for _ in 1 2 3 4 5; do
  [ -n "$LISTE" ] || break
  AS_LISTE="$(printf '%s\n' "$LISTE" | sed 's/.*/"&"/' | paste -sd, -)"
  K="$(osascript <<EOF 2>/dev/null
set hedef to {$AS_LISTE}
set n to 0
tell application "iTerm2"
  repeat with w in windows
    repeat with t in (tabs of w)
      try
        if hedef contains (tty of current session of t) then
          close t
          set n to n + 1
        end if
      end try
    end repeat
  end repeat
end tell
return n
EOF
)"
  KAPANDI=$((KAPANDI + ${K:-0}))
  LISTE="$(bos_ttyler)"
done
echo "$KAPANDI"
