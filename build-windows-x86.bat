@echo off
REM Build embedded Sciter app for Windows (x86).
REM Run this from an "x86 Native Tools Command Prompt for VS".
setlocal enabledelayedexpansion

rem ---- Paths ----------------------------------------------------
set "ROOT=%~dp0"
set "ROOT=%ROOT:~0,-1%"
set "APP_NAME=mi-app"
set "BUILD_DIR=%ROOT%\\build-windows-x86"
set "SRC_DIR=%ROOT%\\src"
set "SDK_DIR=%ROOT%\\sciter-js-sdk-main"
set "SDK_BIN=%SDK_DIR%\\bin\\windows\\x32"
set "PACKFOLDER=%SDK_DIR%\\bin\\windows\\packfolder.exe"
set "RAW_RES=%BUILD_DIR%\\resources_raw.cpp"
set "RES_CPP=%BUILD_DIR%\\resources.cpp"

rem ---- Ensure packfolder.exe is available -----------------------
if not exist "%PACKFOLDER%" (
  set "PACKFOLDER=%SDK_BIN%\\packfolder.exe"
)

rem ---- Verify required SDK files -------------------------------
if not exist "%SDK_BIN%\\sciter.dll" (
  echo [ERROR] No se encontró sciter.dll en "%SDK_BIN%".
  exit /b 1
)

if not exist "%PACKFOLDER%" (
  echo [ERROR] No se encontró packfolder.exe en "%SDK_DIR%\\bin\\windows\\" ni en "%SDK_BIN%".
  exit /b 1
)

rem ---- Prepare build directory ---------------------------------
if not exist "%BUILD_DIR%" mkdir "%BUILD_DIR%"
if exist "%RAW_RES%" del "%RAW_RES%"
if exist "%RES_CPP%" del "%RES_CPP%"

rem ---- 1/4: Pack HTML resources -------------------------------
echo [1/4] Empaquetando recursos HTML...
"%PACKFOLDER%" "%ROOT%\\app" "%RAW_RES%" -v resources
if errorlevel 1 exit /b 1

rem ---- Generate resources.cpp -----------------------------------
>"%RES_CPP%" echo #include "resources_bundle.hpp"
>>"%RES_CPP%" echo namespace raw_resources {\
type "%RAW_RES%" >>"%RES_CPP%"
>>"%RES_CPP%" echo }\
>>"%RES_CPP%" echo namespace resources_bundle {\
>>"%RES_CPP%" echo aux::bytes blob() {\
>>"%RES_CPP%" echo   auto data = const_cast<unsigned char*>(raw_resources::resources);\
>>"%RES_CPP%" echo   return aux::bytes(data, sizeof(raw_resources::resources));\
>>"%RES_CPP%" echo }\
>>"%RES_CPP%" echo }

rem ---- 2/4: Compile executable ---------------------------------
echo [2/4] Compilando ejecutable...
pushd "%BUILD_DIR%"
cl /nologo /EHsc /std:c++17 /O2 /MD /DUNICODE /D_UNICODE ^
  /I "%SDK_DIR%\\include" ^
  /I "%SRC_DIR%" ^
  "%SRC_DIR%\\app.cpp" ^
  "%SDK_DIR%\\include\\sciter-main.cpp" ^
  "%BUILD_DIR%\\resources.cpp" ^
  /Fe:"%BUILD_DIR%\\%APP_NAME%.exe" ^
  /link /SUBSYSTEM:WINDOWS /ENTRY:wmainCRTStartup ^
    Kernel32.lib User32.lib Gdi32.lib Shell32.lib Advapi32.lib Ole32.lib OleAut32.lib ComDlg32.lib ComCtl32.lib UxTheme.lib D2d1.lib Dwrite.lib
if errorlevel 1 (
  popd
  exit /b 1
)
popd

rem ---- 3/4: Copy sciter.dll ------------------------------------
echo [3/4] Copiando sciter.dll...
copy /Y "%SDK_BIN%\\sciter.dll" "%BUILD_DIR%\\sciter.dll" >nul
if errorlevel 1 exit /b 1

rem ---- 4/4: Done -----------------------------------------------
echo [4/4] Listo: "%BUILD_DIR%\\%APP_NAME%.exe"
exit /b 0
