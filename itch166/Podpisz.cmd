@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "BBU_JAVA=java.exe"
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\java.exe" set "BBU_JAVA=%JAVA_HOME%\bin\java.exe"
if exist "%ProgramFiles%\Android\Android Studio\jbr\bin\java.exe" set "BBU_JAVA=%ProgramFiles%\Android\Android Studio\jbr\bin\java.exe"
"%BBU_JAVA%" -Dfile.encoding=UTF-8 Podpisz.java
if errorlevel 1 (
  echo Nie udalo sie podpisac. Sprawdz instrukcje w START_PL.txt.
  pause
  exit /b 1
)
start "" "%~dp0DO_ITCH"
pause
