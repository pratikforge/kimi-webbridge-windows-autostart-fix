# Verification Checklist

Use these checks after installing the helper scripts.

## Startup entries

```powershell
Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run -Name KimiWebBridge
Get-Content "$([Environment]::GetFolderPath('Startup'))\KimiWebBridge.vbs"
Format-Hex "$([Environment]::GetFolderPath('Startup'))\KimiWebBridge.vbs" -Count 16
```

The VBS hex output should start with ASCII bytes for `Set`, not `EF BB BF`.

## Daemon

```powershell
& "$env:USERPROFILE\.kimi-webbridge\bin\kimi-webbridge.exe" status
curl.exe -s http://127.0.0.1:10086/status
Get-NetTCPConnection -LocalPort 10086 -ErrorAction SilentlyContinue
```

The daemon should report `running: true` and listen on `127.0.0.1:10086`.

## Logs

```powershell
Get-Content "$env:USERPROFILE\.kimi-webbridge\logs\autostart.log" -Tail 30
```

Useful messages:

- `daemon already listening`
- `removed stale pid file`
- `daemon listening after start`

## End-to-end command probe

```powershell
curl.exe -s -m 10 -X POST http://127.0.0.1:10086/command -H "Content-Type: application/json" -d '{"action":"list_tabs","args":{},"session":"webbridge-check"}'
```

Expected response:

```json
{"ok":true}
```

If the response says `no extension connected`, open Chrome and click the Kimi WebBridge extension once, then rerun the command.
