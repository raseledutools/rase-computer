@echo off
net session >nul 2>&1
if errorlevel 1 (
  echo Right click kore "Run as administrator" din.
  pause
  exit /b 1
)
sc config w32time start= auto
net start w32time
w32tm /config /manualpeerlist:"time.windows.com,0x9 pool.ntp.org,0x9" /syncfromflags:manual /update
reg add "HKLM\SYSTEM\CurrentControlSet\Services\W32Time\Config" /v MaxPosPhaseCorrection /t REG_DWORD /d 0xFFFFFFFF /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\W32Time\Config" /v MaxNegPhaseCorrection /t REG_DWORD /d 0xFFFFFFFF /f
w32tm /config /update

rem Network connect hole run hobe
schtasks /create /tn "AutoTimeSync" /tr "cmd /c net start w32time & w32tm /resync /force" /sc onevent /ec Microsoft-Windows-NetworkProfile/Operational /mo "*[System[EventID=10000]]" /delay 0000:45 /ru SYSTEM /rl highest /f
if errorlevel 1 goto failed

rem PC chalu holeo run hobe
schtasks /create /tn "AutoTimeSyncBoot" /tr "cmd /c net start w32time & w32tm /resync /force" /sc onstart /delay 0001:00 /ru SYSTEM /rl highest /f
if errorlevel 1 goto failed

rem Battery te thakleo run hobe
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $s = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable; foreach ($n in 'AutoTimeSync','AutoTimeSyncBoot') { Set-ScheduledTask -TaskName $n -Settings $s | Out-Null }"
if errorlevel 1 goto failed

w32tm /resync /force
echo.
echo Setup shesh.
pause
exit /b 0

:failed
echo Task setup hoyni. Upore error ta dekhun.
pause
exit /b 1
