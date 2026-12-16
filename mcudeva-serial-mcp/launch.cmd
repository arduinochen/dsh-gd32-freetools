@echo off
rem Launcher for the GD32 MCUDeva CLI (mcudeva.exe).
rem Finds the newest installed GD32 DevSuite VS Code extension instead of pinning a version,
rem so a DevSuite upgrade does not break this MCP plugin.
rem
rem Invoked by the DSH MCP client as:  cmd /d /c "<this file>" <mcp|serial-mcp>
rem Debug:  set MCUDEVA_LAUNCH_TARGET=show  -> prints the resolved exe and exits.
setlocal enabledelayedexpansion
set "MCUDEVA_EXE="
for %%R in ("%USERPROFILE%\.vscode\extensions" "%USERPROFILE%\.vscode-insiders\extensions" "%USERPROFILE%\.cursor\extensions") do (
  if not defined MCUDEVA_EXE if exist "%%~R" (
    for /f "delims=" %%D in ('dir /b /ad /o-d "%%~R\gigadevicesemiconductor.gd32-devsuite-vscode-*" 2^>nul') do (
      if not defined MCUDEVA_EXE if exist "%%~R\%%D\mcudeva\mcudeva.exe" set "MCUDEVA_EXE=%%~R\%%D\mcudeva\mcudeva.exe"
    )
  )
)
if not defined MCUDEVA_EXE if defined MCUDEVA_EXE_OVERRIDE set "MCUDEVA_EXE=%MCUDEVA_EXE_OVERRIDE%"
if not defined MCUDEVA_EXE (
  echo [mcudeva-launcher] GD32 DevSuite VS Code extension not found. 1>&2
  echo [mcudeva-launcher] Looked for gigadevicesemiconductor.gd32-devsuite-vscode-* under %USERPROFILE%\.vscode\extensions 1>&2
  echo [mcudeva-launcher] Install the GD32 DevSuite extension, or set MCUDEVA_EXE_OVERRIDE to a full mcudeva.exe path. 1>&2
  exit /b 9009
)
if /i "%MCUDEVA_LAUNCH_TARGET%"=="show" (
  echo %MCUDEVA_EXE%
  exit /b 0
)
rem Run from the CLI's own directory so its relative "resources" and "node_modules" resolve.
for %%F in ("%MCUDEVA_EXE%") do set "MCUDEVA_DIR=%%~dpF"
cd /d "%MCUDEVA_DIR%"
"%MCUDEVA_EXE%" %*
exit /b %ERRORLEVEL%
