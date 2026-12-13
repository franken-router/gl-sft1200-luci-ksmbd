# LuCI Web UI for ksmbd on OpenWrt 18.06 (GL.iNet Opal / GL-SFT1200)

I created the Luci interface for ksmbd using the help of Google AI assistant on the spur of the moment idea I had in my head, when it actually worked on my opal, I was in awe that it actually worked first time. I was so happy with the results I had to share it with the rest of community, I do hope it works well for you.
as a note, whilst all the buttons exist I haven't personally tried every single thing yet, I don't see any reason they won't work out of the box.
however I can't guarantee that it works flawlessly so make sure you perform a backup configuration of your router before making any changes.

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
wget -O - https://raw.githubusercontent.com/franken-router/gl-sft1200-luci-ksmbd/main/uninstall.sh | sh
```
