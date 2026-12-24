#!/bin/bash
echo "DIAG pwd=$(pwd) home=$HOME"
wine --version; uname -r; ulimit -s; ulimit -v
grep -E ' /AMP| /home| /tmp| / ' /proc/mounts
exec 6>display.log
/usr/bin/Xvfb -displayfd 6 -nolisten tcp -nolisten unix &
XVFB_PID=$!
for i in $(seq 30); do [[ -s display.log ]] && break; sleep 1; done
read -r DPY_NUM < display.log; rm display.log
export DISPLAY=:$DPY_NUM WINEARCH=win64 WINEDEBUG=fixme-all WINEDLLOVERRIDES="mscoree,mshtml="
wget -q https://raw.githubusercontent.com/Winetricks/winetricks/refs/tags/20260125/src/winetricks && chmod +x winetricks
for P in "$(pwd)/interstellar-rift/.wine" "/tmp/irdiag-pfx"; do
  export WINEPREFIX="$P"
  echo "===== DIAG prefix $P"
  wineboot --init >/dev/null 2>&1; echo "DIAG wineboot rc=$?"
  wine cmd /c echo DIAG-64bit-ok 2>&1 | tail -3
  wine 'C:\windows\syswow64\cmd.exe' /c echo DIAG-32bit-ok 2>&1 | tail -3
  timeout 1800 ./winetricks -q vcrun2012 > wt.log 2>&1; echo "DIAG vcrun2012 rc=$?"; grep -E 'err:|returned status|Aborting' wt.log | tail -5
  wineserver -k; sleep 2
done
cp -r /tmp/irdiag-pfx/drive_c/windows/syswow64/msvcr110.dll . 2>/dev/null && echo "DIAG tmp prefix has msvcr110"
rm -rf /tmp/irdiag-pfx
kill $XVFB_PID
echo DIAG done
exit 0
