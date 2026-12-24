#!/bin/bash
exec 6>display.log
/usr/bin/Xvfb -displayfd 6 -nolisten tcp -nolisten unix &
XVFB_PID=$!
for i in $(seq 30); do [[ -s display.log ]] && break; sleep 1; done
read -r DPY_NUM < display.log; rm display.log
export DISPLAY=:$DPY_NUM WINEARCH=win64 WINEDEBUG=fixme-all WINEDLLOVERRIDES="mscoree,mshtml="
wget -q https://raw.githubusercontent.com/Winetricks/winetricks/refs/tags/20260125/src/winetricks && chmod +x winetricks
T=$(mktemp -d); export WINEPREFIX="$T/pfx"; mkdir -p "$WINEPREFIX"
echo "===== DIAG prefix local $WINEPREFIX"
wineboot --init >/dev/null 2>&1; echo "DIAG wineboot rc=$?"
timeout 1800 ./winetricks -q vcrun2012 > wt.log 2>&1; echo "DIAG local vcrun2012 rc=$?"; grep -E 'err:|returned status' wt.log | tail -3
wineserver -k; sleep 2; rm -rf "$T"
export WINEPREFIX="$(pwd)/interstellar-rift/.wine"
echo "===== DIAG prefix share $WINEPREFIX"
wineboot --init >/dev/null 2>&1
X64=$(ls ~/.cache/winetricks/vcrun2012/vcredist_x64.exe 2>/dev/null)
echo "DIAG x64 file: $X64"
[[ -n "$X64" ]] && { timeout 900 wine "$X64" /q > x64.log 2>&1; echo "DIAG share vcredist_x64 rc=$?"; grep -E 'err:' x64.log | tail -3; }
ls "$WINEPREFIX/drive_c/windows/system32/msvcr110.dll" 2>/dev/null && echo "DIAG msvcr110 x64 present"
timeout 3000 ./winetricks -q dotnet48 > dn.log 2>&1; echo "DIAG share dotnet48 rc=$?"; grep -E 'err:|returned status' dn.log | tail -5
kill $XVFB_PID
echo DIAG done
exit 0
