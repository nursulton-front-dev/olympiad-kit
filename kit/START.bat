@echo off
setlocal DisableDelayedExpansion
call "%~dp0SETUP.bat"
exit /b %ERRORLEVEL%
