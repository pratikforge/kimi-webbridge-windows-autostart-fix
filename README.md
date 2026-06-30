# Kimi WebBridge Windows Autostart Fix

Unofficial Windows helper scripts for Kimi WebBridge daemon startup issues.

These scripts are for Windows users whose Kimi WebBridge extension shows **Browser assistant is not ready** after reboot, even though Kimi WebBridge was installed correctly.

## What this fixes

This toolkit handles two Windows-specific failure modes:

- A stale `%USERPROFILE%\.kimi-webbridge\daemon.pid` file can block daemon startup after a crash or reboot.
- A Startup-folder `.vbs` file saved with a UTF-8 byte order mark can fail with Windows Script Host error `800A0408 Invalid character`.

The starter also verifies the real daemon HTTP endpoint at `http://127.0.0.1:10086/status` instead of trusting a process start message.

## What this does not include

This repository intentionally does not include:

- Kimi WebBridge binaries
- `.kimi-webbridge\identity.json`
- daemon PID files
- logs
- Chrome profile data
- user-specific paths

Install Kimi WebBridge normally before using these helper scripts.

## Install

Open PowerShell in this repository and run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1
```

The installer copies:

- `scripts\autostart.ps1` to `%USERPROFILE%\.kimi-webbridge\autostart.ps1`
- `scripts\start-kimi.bat` to `%USERPROFILE%\.kimi-webbridge\start-kimi.bat`
- `scripts\KimiWebBridge.vbs` to the current user's Startup folder

It also creates this current-user startup entry:

```text
HKCU\Software\Microsoft\Windows\CurrentVersion\Run\KimiWebBridge
```

No admin privileges are required.

## Verify

After install, run:

```powershell
& "$env:USERPROFILE\.kimi-webbridge\bin\kimi-webbridge.exe" status
curl.exe -s http://127.0.0.1:10086/status
Get-Content "$env:USERPROFILE\.kimi-webbridge\logs\autostart.log" -Tail 20
```

Expected daemon status includes:

```json
{"running":true,"port":10086}
```

If Chrome is open and the Kimi WebBridge extension is awake, status should also show:

```json
{"extension_connected":true}
```

## Uninstall these helper scripts

This removes only the autostart entries created by this repository. It does not uninstall Kimi WebBridge.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\scripts\uninstall.ps1
```

## Notes for agents

When applying this fix for a user:

- Do not upload or commit the user's live `%USERPROFILE%\.kimi-webbridge` directory.
- Do not commit `identity.json`, `daemon.pid`, `logs`, or `bin\kimi-webbridge.exe`.
- Confirm the VBS file starts with ASCII text, not `EF BB BF`.
- Verify with the HTTP status endpoint after startup.
