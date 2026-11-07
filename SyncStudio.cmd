@echo off
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0SyncStudio.ps1" %*
exit /b %errorlevel%
