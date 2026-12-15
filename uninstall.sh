#!/bin/sh
set -e

echo "Reverting custom LuCI ksmbd interface back to default Samba..."

# Restore original LuCI Samba files
if [ -f /root/samba.lua.orig ]; then
    mv /root/samba.lua.orig /usr/lib/lua/luci/model/cbi/samba.lua
else
    echo "Warning: /root/samba.lua.orig not found."
fi

if [ -f /root/controller_samba.lua.orig ]; then
    mv /root/controller_samba.lua.orig /usr/lib/lua/luci/controller/samba.lua
else
    echo "Warning: /root/controller_samba.lua.orig not found."
fi

# Restore original smb.conf if it was backed up during install
if [ -f /etc/ksmbd/smb.conf.bak ]; then
    rm -f /etc/ksmbd/smb.conf
    mv /etc/ksmbd/smb.conf.bak /etc/ksmbd/smb.conf
fi

# Remove the ksmbd section from /etc/config/ucitrack
uci -q delete ucitrack.@ksmbd[-1] && uci commit ucitrack || true

# Restore executable flag on legacy samba init script
[ -f /etc/init.d/samba ] && chmod +x /etc/init.d/samba

# Clear LuCI cache
rm -rf /tmp/luci-*

echo "Uninstall complete! Refresh LuCI to return to the default Samba interface."
