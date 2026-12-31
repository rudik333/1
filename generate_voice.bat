@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "PY=C:\Users\Administrator\AppData\Local\Programs\Python\Python312\python.exe"
if exist "%PY%" (
    "%PY%" make_voice.py %*
    goto :check
)
python make_voice.py %*
:check
if %errorlevel% neq 0 pause
