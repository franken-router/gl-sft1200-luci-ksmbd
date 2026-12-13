# LuCI Web UI for ksmbd on OpenWrt 18.06 (GL.iNet Opal / GL-SFT1200)

`luci-app-ksmbd` is not available in the official OpenWrt 18.06 repositories used by the GL.iNet Opal (GL-SFT1200). This lightweight patch repurposes the existing Lua-based `luci-app-samba` interface to manage `/etc/config/ksmbd` and `/etc/ksmbd/smb.conf.template` natively with zero extra RAM overhead.

## Features
- **General Settings:** Configure server `Description` and `Workgroup`.
- **Template Editor:** Edit `/etc/ksmbd/smb.conf.template` directly from LuCI.
- **User Management:** Add/remove `ksmbd` users with masked password fields.
- **Share Management:** Configure shared directories including `Allowed users`, `Read list`, `Write list`, masks, and guest/read-only flags.
- **Auto-Reload:** Automatically restarts `ksmbd` when clicking **Save & Apply**.

## Prerequisites
- OpenWrt 18.06 (tested on GL.iNet GL-SFT1200 Opal)
- `ksmbd-server` and `luci-app-samba` installed

## One-Line Install
SSH into your router and run:
```sh
wget -O - https://raw.githubusercontent.com/franken-router/gl-sft1200-luci-ksmbd/main/install.sh | sh
```

## Note on Template Placeholders
To allow **General Settings** to dynamically update your `smb.conf`, ensure your `/etc/ksmbd/smb.conf.template` uses `|DESCRIPTION|` and `|WORKGROUP|` under `[global]`:
```ini
[global]
    server string = |DESCRIPTION|
    workgroup = |WORKGROUP|
```

## Uninstall / Revert
To completely remove the custom `ksmbd` UI, clean up `ucitrack`, and restore the original `luci-app-samba` interface (without deleting your `/etc/config/ksmbd` shares or users), run:
```sh
wget -O -https://raw.githubusercontent.com/franken-router/gl-sft1200-luci-ksmbd/main/uninstall.sh | sh
```
