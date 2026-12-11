@echo off
rem Delegates to the Gradle wrapper bundled with the fetched SDL3 android-project.
setlocal
set HERE=%~dp0
set WRAPPER=%HERE%..\..\autark-cache\extern\sdl3\android-project\gradlew.bat
if not exist "%WRAPPER%" (
  echo error: %WRAPPER% not found; run the Autark Android build first 1>&2
  exit /b 1
)
call "%WRAPPER%" -p "%HERE%" %*

