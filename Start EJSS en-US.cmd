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
start "" "%EJSS_JAVA%" -Xmx512m "-Duser.home=%CD%\workspace\config" "-Dhome=%CD%\workspace" -Duser.language=en -Duser.country=US -Dcodebase=. -cp "lib/*" org.ejs.tool.Osejs -locale en US "JavascriptExamples/MassAndSpring.ejss"
popd
