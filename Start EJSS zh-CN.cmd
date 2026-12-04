@echo off
setlocal
pushd "%~dp0" || exit /b 1
set "EJSS_JAVA=javaw.exe"
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\javaw.exe" set "EJSS_JAVA=%JAVA_HOME%\bin\javaw.exe"
if "%EJSS_JAVA%"=="javaw.exe" (
    where javaw.exe >nul 2>&1
    if errorlevel 1 (
        echo Java 17 or later is required. See README.md.
        pause
        popd
        exit /b 1
    )
)
if not exist "ejss-zh-cn-addon\locale.jar" (
    echo Run Install-Patch.ps1 before opening EJSS in Chinese.
    pause
    popd
    exit /b 1
)
start "" "%EJSS_JAVA%" -Xmx512m "-Duser.home=%CD%\workspace\config" "-Dhome=%CD%\workspace" -Duser.language=zh -Duser.country=CN -Dcodebase=. -cp "ejss-zh-cn-addon/locale.jar;ejss-zh-cn-addon/display-layer.jar;lib/*" ejss.localization.ChineseEditor -locale zh CN "JavascriptExamples/MassAndSpring_zh_CN.ejss"
popd
