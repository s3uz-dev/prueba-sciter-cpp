@echo off
rem ------------------------------------------------------------
rem Build script for Sciter C++ project targeting Windows x86 (32‑bit)
rem ------------------------------------------------------------

rem ---- Configuration ------------------------------------------------
set "PROJECT_ROOT=%~dp0"
set "SRC_DIR=%PROJECT_ROOT%src"
set "BUILD_DIR=%PROJECT_ROOT%build_x86"
set "OUTPUT_EXE=%BUILD_DIR%\\MyApp_x86.exe"

rem Choose compiler: MSVC (cl) or MinGW (gcc). Adjust the path if needed.
rem ------------------------------------------------------------
rem Uncomment the block you want to use.

:: ==== MSVC (Visual Studio) ==== 
:: set "VCVARSALL=%ProgramFiles(x86)%\\Microsoft Visual Studio\\2022\\Community\\VC\Auxiliary\Build\\vcvarsall.bat"
:: if not exist "%VCVARSALL%" (
::   echo Visual Studio not found. Please install VS 2022 Community or adjust the path.
::   exit /b 1
:: )
:: call "%VCVARSALL%" x86
:: set "COMPILER=cl"
:: set "CFLAGS=/nologo /W4 /O2 /MT /EHsc /DWIN32 /D_WINDOWS /DUNICODE /D_UNICODE"
:: set "LDFLAGS=kernel32.lib user32.lib gdi32.lib shell32.lib"

:: ==== MinGW (mingw-w64) ==== 
set "MINGW_PATH=C:\\mingw-w64\\i686-w64-mingw32\\bin"
if not exist "%MINGW_PATH%" (
  echo MinGW not found at %MINGW_PATH%. Please install mingw-w64 (i686) and adjust the path.
  exit /b 1
)
set "PATH=%MINGW_PATH%;%PATH%"
set "COMPILER=gcc"
set "CFLAGS=-Wall -O2 -static -m32"
set "LDFLAGS=-luser32 -lgdi32 -lshell32"

rem ---- Clean previous build ------------------------------------------------
if exist "%BUILD_DIR%" rd /s /q "%BUILD_DIR%"
mkdir "%BUILD_DIR%"

rem ---- Compile ------------------------------------------------
pushd "%SRC_DIR%"
for %%f in (*.cpp) do (
    echo Compiling %%f ...
    %COMPILER% %CFLAGS% -c "%%f" -o "%BUILD_DIR%\\%%~nf.obj"
)

rem ---- Link ------------------------------------------------
%COMPILER% %CFLAGS% "%BUILD_DIR%\\*.obj" -o "%OUTPUT_EXE%" %LDFLAGS%

if exist "%OUTPUT_EXE%" (
    echo Build succeeded: %OUTPUT_EXE%
) else (
    echo Build failed.
)
popd

rem ------------------------------------------------------------
rem End of script
rem ------------------------------------------------------------
