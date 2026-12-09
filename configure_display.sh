#!/usr/bin/env bash

# Finishes the single-display setup whose files copy_system_files.sh installs
# (etc/X11/xorg.conf, etc/gdm3/custom.conf, etc/dconf): GDM logs autotrainer in on :0 with or
# without a monitor, and NoMachine shares that display instead of creating its own.
# Run as root. X and GDM changes take effect at the next reboot.

set -e

if test "$(id -u)" -ne 0
then
    echo "Run as root: sudo $0" >&2
    exit 1
fi

# 128-byte EDID for a 1920x1080@60 panel (standard CEA timing), referenced by CustomEDID in
# /etc/X11/xorg.conf. Kept as text because .gitattributes treats every file as text.
edid_base64='AP///////wAx2IAQAAAAAAUkAQOANB14Cu6Ro1RMmSYPUFQhCADRwAEBAQEBAQEBAQEBAQEBAjqAGHE4LUBYLEUADyghAAAeAAAA/QAySx5RDwAKICAgICAgAAAA/ABIZWFkbGVzczEwODBwAAAAEAAAAAAAAAAAAAAAAAAAAJg='
echo "${edid_base64}" | base64 -d > /etc/X11/edid-1080p.bin
chmod 644 /etc/X11/edid-1080p.bin

dconf update

systemctl set-default graphical.target

nx_etc=/usr/NX/etc
if test -d "${nx_etc}"
then
    # Headless setups enabled CreateDisplay/DisplayOwner, which makes NoMachine run its own
    # virtual display (:1001 and up) that never reaches a monitor. Commenting them out restores
    # the default: share the physical display :0.
    for cfg in "${nx_etc}/server.cfg" "${nx_etc}/node.cfg"
    do
        test -f "${cfg}" || continue
        cp -n "${cfg}" "${cfg}.orig"
        sed -i -E 's/^(CreateDisplay|DisplayOwner|DisplayGeometry)[[:space:]]/#&/' "${cfg}"
    done
    /usr/NX/bin/nxserver --restart
else
    echo "NoMachine is not installed (${nx_etc} missing); install it, then re-run $0" >&2
fi

echo "Display configuration complete. Reboot to apply the X and GDM changes."
