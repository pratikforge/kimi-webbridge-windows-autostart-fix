Set oShell = CreateObject("WScript.Shell")
oShell.Run """" & CreateObject("WScript.Shell").ExpandEnvironmentStrings("%USERPROFILE%") & "\.kimi-webbridge\start-kimi.bat" & """", 0, False
