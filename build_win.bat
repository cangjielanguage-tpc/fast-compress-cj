@echo off
setlocal
set "PROJECT_DIR=%~dp0"
set "LIB_DIR=%PROJECT_DIR%lib"

rem ---------------------------------------------------------------------------
rem fast path: prebuilt native dependencies in lib\ + cjpm build (no msys2).
rem On CI the files in lib\ are provided from the ci_lib repo before the build;
rem locally they come from a previous source build.
rem built from pinned sources: snappy 1.1.10 / bitshuffle 0.3.4 (incl. lz4).
rem ---------------------------------------------------------------------------
set "DEPS=libsnappy.dll snappy.h snappy-stubs-public.h libbitshuffle.dll bitshuffle.h bitshuffle_core.h liblz4.dll libgcc_s_seh-1.dll libstdc++-6.dll libwinpthread-1.dll libnative.dll"

set "MISSING=0"
for %%f in (%DEPS%) do (
    if not exist "%LIB_DIR%\%%f" set "MISSING=1"
)
if "%MISSING%"=="1" goto :fallback

echo use prebuilt native dependencies in lib\
cd /d "%PROJECT_DIR%"
echo start build snappy4cj
cjpm build -V
if errorlevel 1 exit /b 1
echo end build snappy4cj
exit /b 0

rem ---------------------------------------------------------------------------
rem fallback: build snappy/bitshuffle from source via msys2
rem ---------------------------------------------------------------------------
:fallback
if not exist "C:\msys64\usr\bin\bash.exe" (
    echo [error] prebuilt native dependencies missing in lib\ and msys2 not found at C:\msys64.
    echo [error] provide the prebuilt files in lib\ or install msys2/mingw64/cmake to build from source.
    exit /b 1
)
echo fall back to source build via msys2
rem "C:\msys64"为msys2路径，请自行替换
set "MSYS2_PATH_TYPE=inherit" & set "MSYSTEM=MINGW64" & C:\msys64\usr\bin\bash --login -i -c 'sh "%~dp0/build_win.sh"'
