#!/bin/bash
# The 32-bit server fails its file checks when inode numbers don't fit in 32 bits,
# as on the Windows host folder that a container instance on Windows runs from.
# In that case it runs from a container-local copy of the game files, with the
# settings and logs folders linked back so they stay in the instance.
cd "$(dirname "$0")" || exit 1
if [ "$(stat -c %i .)" -gt 4294967295 ]; then
    run=/tmp/bf1942
    rm -rf "$run" && mkdir -p "$run" || exit 1
    mkdir -p mods/bf1942/settings mods/bf1942/logs
    tar -cf - --exclude=./mods/bf1942/settings --exclude=./mods/bf1942/logs . | tar -xf - -C "$run" || exit 1
    ln -s "$PWD/mods/bf1942/settings" "$run/mods/bf1942/settings"
    ln -s "$PWD/mods/bf1942/logs" "$run/mods/bf1942/logs"
    cd "$run" || exit 1
fi
exec ./bf1942_lnxded "$@"
