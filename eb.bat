@echo off
setlocal
python "%~dp0tools\eb_studio.py" %*
exit /b %ERRORLEVEL%
