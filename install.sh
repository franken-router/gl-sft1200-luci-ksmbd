#!/bin/sh
set -e

echo "Installing custom LuCI ksmbd interface for OpenWrt 18.06 / GL-SFT1200..."

if [ ! -f /etc/init.d/ksmbd ]; then
    echo "Error: /etc/init.d/ksmbd not found. Please install ksmbd-server first."
    exit 1
fi

if [ ! -f /usr/lib/lua/luci/model/cbi/samba.lua ]; then
    echo "Error: luci-app-samba base files not found. Please install luci-app-samba first."
    exit 1
fi

# Backup original files if backups don't exist
[ -f /root/samba.lua.orig ] || cp /usr/lib/lua/luci/model/cbi/samba.lua /root/samba.lua.orig
[ -f /root/controller_samba.lua.orig ] || cp /usr/lib/lua/luci/controller/samba.lua /root/controller_samba.lua.orig

# Ensure /etc/ksmbd/smb.conf is symlinked so UCI/LuCI changes take effect
if [ -f /etc/ksmbd/smb.conf ] && [ ! -L /etc/ksmbd/smb.conf ]; then
    mv /etc/ksmbd/smb.conf /etc/ksmbd/smb.conf.bak
    ln -sf /var/etc/ksmbd/smb.conf /etc/ksmbd/smb.conf
fi

# Write custom ksmbd CBI model
cat << 'EOF' > /usr/lib/lua/luci/model/cbi/samba.lua
-- Custom ksmbd LuCI Interface for OpenWrt 18.06 (GL-SFT1200)

m = Map("ksmbd", translate("Network Shares (ksmbd)"))

s = m:section(TypedSection, "globals", "ksmbd")
s.anonymous = true

s:tab("general",  translate("General Settings"))
s:tab("template", translate("Edit Template"))

s:taboption("general", Value, "description", translate("Description"))
s:taboption("general", Value, "workgroup", translate("Workgroup"))

tmpl = s:taboption("template", Value, "_tmpl",
	translate("Edit the template that is used for generating the ksmbd configuration."),
	translate("This is the content of the file '/etc/ksmbd/smb.conf.template' from which your ksmbd configuration will be generated. " ..
		"Values enclosed by pipe symbols ('|') should not be changed. They get their values from the 'General Settings' tab."))

tmpl.template = "cbi/tvalue"
tmpl.rows = 20

function tmpl.cfgvalue(self, section)
	return nixio.fs.readfile("/etc/ksmbd/smb.conf.template")
end

function tmpl.write(self, section, value)
	value = value:gsub("\r\n?", "\n")
	nixio.fs.writefile("/etc/ksmbd/smb.conf.template", value)
end

-- Users Section
u = m:section(TypedSection, "user", translate("Users"),
	translate("Manage user accounts and passwords for ksmbd authentication."))
u.anonymous = true
u.addremove = true
u.template = "cbi/tblsection"

un = u:option(Value, "name", translate("Username"))
un.size = 14

up = u:option(Value, "password", translate("Password"))
up.password = true
up.size = 14

-- Shared Directories Section
s = m:section(TypedSection, "share", translate("Shared Directories"),
	translate("Please add directories to share. Each directory refers to a folder on a mounted device."))
s.anonymous = true
s.addremove = true
s.template = "cbi/tblsection"

nm = s:option(Value, "name", translate("Name"))
nm.size = 14

pth = s:option(Value, "path", translate("Path"))
pth.size = 14
if nixio.fs.access("/etc/config/fstab") then
	pth.titleref = luci.dispatcher.build_url("admin", "system", "fstab")
end

au = s:option(Value, "users", translate("Allowed users"))
au.rmempty = true
au.size = 14

rl = s:option(Value, "read_list", translate("Read list"))
rl.rmempty = true
rl.size = 10

wl = s:option(Value, "write_list", translate("Write list"))
wl.rmempty = true
wl.size = 10

ro = s:option(Flag, "read_only", translate("Read-only"))
ro.rmempty = false
ro.enabled = "yes"
ro.disabled = "no"

br = s:option(Flag, "browseable", translate("Browseable"))
br.rmempty = false
br.default = "yes"
br.enabled = "yes"
br.disabled = "no"

go = s:option(Flag, "guest_ok", translate("Allow guests"))
go.rmempty = false
go.enabled = "yes"
go.disabled = "no"

cm = s:option(Value, "create_mask", translate("Create mask"),
	translate("Mask for new files"))
cm.rmempty = true
cm.size = 4

dm = s:option(Value, "dir_mask", translate("Directory mask"),
	translate("Mask for new directories"))
dm.rmempty = true
dm.size = 4

function m.on_after_commit(self)
	luci.sys.call("[ -f /etc/ksmbd/ksmbdpwd.db.bak ] || cp /etc/ksmbd/ksmbdpwd.db /etc/ksmbd/ksmbdpwd.db.bak 2>/dev/null; rm -f /etc/ksmbd/ksmbdpwd.db")
	local uci = luci.model.uci.cursor()
	uci:foreach("ksmbd", "user", function(s)
		if s.name and #s.name > 0 then
			local u = s.name:gsub('"', '\\"')
			local p = (s.password or ""):gsub('"', '\\"')
			luci.sys.call('ksmbd.adduser -i /etc/ksmbd/ksmbdpwd.db -a "' .. u .. '" -p "' .. p .. '" >/dev/null 2>&1')
		end
	end)
	luci.sys.call("/etc/init.d/ksmbd restart >/dev/null 2>&1")
end


return m
EOF

# Stop and disable legacy samba daemon so it cannot hijack port 445 on boot
if [ -f /etc/init.d/samba ]; then
    /etc/init.d/samba stop >/dev/null 2>&1 || true
    /etc/init.d/samba disable >/dev/null 2>&1 || true
#remove execute flag so hotplug doesn't restart samba
	chmod -x /etc/init.d/samba
fi

# Rename menu item to ksmbd
sed -i 's/_("Network Shares")/_("ksmbd")/g; s/_("Samba")/_("ksmbd")/g' /usr/lib/lua/luci/controller/samba.lua

# Register ucitrack and clear LuCI cache
grep -q "config ksmbd" /etc/config/ucitrack || printf "\nconfig ksmbd\n\toption init 'ksmbd'\n" >> /etc/config/ucitrack
rm -rf /tmp/luci-*

echo "Done! Refresh LuCI and navigate to Services -> ksmbd."
