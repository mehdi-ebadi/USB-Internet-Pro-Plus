<img width="1290" height="860" alt="1796975700711" src="https://github.com/user-attachments/assets/4770687e-737e-4d18-a403-b0b46a281ad9" />
# USB-Internet-Pro-Plus
 Remote NDIS / RNDIS / USB Ethernet
USB Internet Pro Plus — Free Edition (v1.0.7)
English Overview

What it is
USB Internet Pro Plus is a lightweight Windows desktop utility (a PowerShell + WinForms GUI)
that lets you share an Android phone's mobile data with your PC over a USB cable and browse
the phone's storage from Windows — both with a single click.

Key features
- One-click internet: detects the USB (RNDIS / USB Ethernet) adapter, enables USB tethering
  automatically through ADB, and repairs IP/DNS settings without any confirmation prompts.
- One-click phone storage: switches the phone to MTP (File Transfer) mode automatically and
  opens the device in Windows Explorer; lists /sdcard in the activity log when ADB is connected.
- ADB integration: locates adb.exe automatically (app folder, Android SDK, PATH) and can
  auto-install Google's platform-tools if missing; falls back to the manual RNDIS/tethering
  flow when ADB is unavailable.
- No PC-side confirmations: the only prompt is the one-time "Allow USB debugging" dialog on
  the phone; after you approve it (Always allow), everything becomes automatic.
- Live dashboard: adapter, IPv4, gateway, internet/DNS status, and approximate MTP device detection.
- Diagnostics: gateway ping, TCP/443 test, DNS resolution, system info, and a copyable/savable log.
- Safety: automatically backs up the adapter's IP/DNS configuration before any repair.

Requirements
- Windows 10/11.
- An Android phone with a data-capable USB cable.
- One-time setup on the phone: enable Developer options and USB debugging, then approve the
  "Allow USB debugging" prompt.

How to use
1. Connect the phone with a data USB cable and unlock it.
2. Run Run-USB-Internet-Pro-Plus.bat (it elevates to administrator automatically).
3. Click "One-click connect to internet" (approve the on-phone debugging prompt only the first time).
4. Click "View phone storage (one click)" to open the phone in This PC.

Building the installer
- Install Inno Setup 7 (or 6).
- Run Build-Installer.bat; it prefers Inno Setup 7 and outputs
  Output\USB-Internet-Pro-Plus-Setup-1.0.7.exe.

Notes / limitations
- Free edition: no subscription and no activation code.
- Enabling USB debugging requires a one-time manual step in Android settings.
- MTP and USB tethering generally cannot be active at the same time; the app switches modes per action.
- The installer is currently unsigned; code signing is recommended for public distribution.
- The MTP indicator is based on Windows Plug-and-Play device names and may not detect every phone model.

Files
- USB-Internet-Pro-Plus.ps1 — main application (GUI + logic).
- Run-USB-Internet-Pro-Plus.bat — launcher (auto-elevates to administrator).
- USB-Internet-Pro-Plus-Installer.iss — Inno Setup script.
- Build-Installer.bat — builds the installer.
- Persian guide: راهنمای-فارسی.txt
- CHANGELOG-AND-ROADMAP.txt — changelog and roadmap.
