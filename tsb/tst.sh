#!/bin/bash
# tst = "tüm sekmeleri taşı": bütün iTerm2 pencerelerindeki sekmeleri tek pencerede toplar.
# iTerm2'nin kendi Window > Merge All Windows komutu. Sekme kapatmaz, oturum öldürmez.
once=$(osascript -e 'tell application "iTerm2" to count of windows' 2>/dev/null)
[ -z "$once" ] && { echo "iTerm2 açık değil."; exit 0; }
[ "$once" -le 1 ] && { echo "Zaten tek pencere."; exit 0; }
osascript <<'AS'
tell application "iTerm2" to activate
delay 0.3
tell application "System Events" to tell process "iTerm2"
  try
    click menu item "Merge All Windows" of menu 1 of menu item "Arrange Windows" of menu "Window" of menu bar 1
  on error
    click menu item "Merge All Windows" of menu "Window" of menu bar 1
  end try
end tell
AS
sleep 2.5
sonra=$(osascript -e 'tell application "iTerm2" to count of windows')
sekme=$(osascript -e 'tell application "iTerm2" to count of tabs of window 1')
echo "Pencere: $once -> $sonra, ilk penceredeki sekme: $sekme"
