@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "PY=C:\Users\Administrator\AppData\Local\Programs\Python\Python312\python.exe"
if exist "%PY%" (
    "%PY%" start_local.py %*
    goto :end
)
python start_local.py %*
if %errorlevel%==9009 (
    py -3 start_local.py %*
)
:end
