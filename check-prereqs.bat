@echo off
REM Checks the prerequisites for the Kafka demo and says what is missing and what to do.
REM Safe to run any time. It does not install or change anything.
setlocal
cd /d "%~dp0"
set PROBLEMS=0
set ROOT=%~dp0

echo.
echo Checking prerequisites for the Kafka demo...
echo.

call :windows
call :tools
call :java
call :python
call :ports
call :folder
call :internet

echo.
echo ------------------------------------------------------------
if %PROBLEMS%==0 goto :allgood
echo %PROBLEMS% required item(s) need fixing. See the [MISSING] lines above,
echo fix them, then run check-prereqs.bat again.
goto :end
:allgood
echo All required checks passed. Next run: .\setup-kafka.bat
:end
echo.
pause
endlocal
exit /b 0

REM ------------------------------------------------------------
:ok
echo [OK]      %~1
exit /b 0

:warn
echo [WARNING] %~1
echo           What to do: %~2
exit /b 0

:bad
set /a PROBLEMS+=1
echo [MISSING] %~1
echo           What to do: %~2
exit /b 0

REM ------------------------------------------------------------
:windows
set BUILD=0
for /f "tokens=3" %%i in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CurrentBuildNumber 2^>nul') do set BUILD=%%i
if %BUILD% GEQ 17134 goto :windows_ok
call :bad "Windows is too old (build %BUILD%)" "Update to Windows 10 version 1803 or newer, or Windows 11."
exit /b 0
:windows_ok
call :ok "Windows build %BUILD%"
exit /b 0

REM ------------------------------------------------------------
:tools
where curl >nul 2>&1
if errorlevel 1 (call :bad "curl not found" "It is built into Windows 10 build 17134 or newer and Windows 11. Update Windows.") else (call :ok "curl found")
where tar >nul 2>&1
if errorlevel 1 (call :bad "tar not found" "It is built into Windows 10 build 17134 or newer and Windows 11. Update Windows.") else (call :ok "tar found")
exit /b 0

REM ------------------------------------------------------------
:java
where java >nul 2>&1
if errorlevel 1 goto :java_missing
set JV=
set JM=0
for /f "tokens=3" %%v in ('java -version 2^>^&1 ^| findstr /i "version"') do if not defined JV set JV=%%~v
for /f "delims=." %%m in ("%JV%") do set JM=%%m
if %JM% LSS 21 goto :java_old
if %JM% GTR 23 call :warn "Java %JV% is newer than tested" "Kafka 3.9 is only tested up to Java 23. If Kafka fails to start, install Java 21."
call :ok "Java %JV%"
exit /b 0
:java_missing
call :bad "Java not found" "Install Java 21 from https://adoptium.net (JDK 21, Windows x64) or run: winget install EclipseAdoptium.Temurin.21.JDK  Then open a NEW window and run this check again."
exit /b 0
:java_old
call :bad "Java %JV% is too old, version 21 is needed" "Install Java 21 from https://adoptium.net or run: winget install EclipseAdoptium.Temurin.21.JDK  Then open a NEW window and run this check again."
exit /b 0

REM ------------------------------------------------------------
:python
python --version >nul 2>&1
if errorlevel 1 goto :python_missing
set PV=
for /f "tokens=2" %%v in ('python --version 2^>^&1') do set PV=%%v
for /f "tokens=1,2 delims=." %%a in ("%PV%") do set PMAJ=%%a& set PMIN=%%b
if not "%PMAJ%"=="3" goto :python_bad
if %PMIN% LSS 8 goto :python_bad
if %PMIN% GTR 12 call :warn "Python %PV% is newer than the tested range 3.8 to 3.12" "It will probably work. If the pip install fails, install Python 3.12."
call :ok "Python %PV%"
exit /b 0
:python_missing
call :bad "Python not found" "Install Python 3.12 from https://www.python.org/downloads and tick Add python.exe to PATH. If the Microsoft Store opened, close it and install from python.org instead. Then open a NEW window."
exit /b 0
:python_bad
call :bad "Python %PV% is not supported, 3.8 to 3.12 is needed" "Install Python 3.12 from https://www.python.org/downloads and tick Add python.exe to PATH. Then open a NEW window."
exit /b 0

REM ------------------------------------------------------------
:ports
for %%p in (9092 9093 8099) do call :port %%p
exit /b 0
:port
netstat -ano | findstr /R /C:":%1 .*LISTENING" >nul
if errorlevel 1 goto :port_free
call :warn "Port %1 is already in use" "If Kafka or the web UI is already running, that is fine. Otherwise close the program using it: run netstat -ano and look for :%1 to find its process ID."
exit /b 0
:port_free
call :ok "Port %1 is free"
exit /b 0

REM ------------------------------------------------------------
:folder
if not "%ROOT: =%"=="%ROOT%" goto :folder_space
powershell -NoProfile -Command "exit ([int]('%ROOT:~0,-1%'.Length -gt 15))"
if errorlevel 1 goto :folder_long
call :ok "Folder path is short and has no spaces"
exit /b 0
:folder_space
call :bad "Folder path contains spaces: %ROOT%" "Move this folder to a short path with no spaces, for example C:\kafkademo"
exit /b 0
:folder_long
call :bad "Folder path is longer than 15 characters: %ROOT%" "Kafka fails with the error input line is too long on long paths. Move this folder to a short path, for example C:\kafkademo"
exit /b 0

REM ------------------------------------------------------------
:internet
set NEED_KAFKA=0
set NEED_UI=0
if not exist kafka if not exist kafka_2.13-3.9.0.tgz set NEED_KAFKA=1
if not exist kafka-ui\api-v1.4.2.jar set NEED_UI=1
if %NEED_KAFKA%==0 if %NEED_UI%==0 (call :ok "Internet not needed, everything is already downloaded") & exit /b 0
if %NEED_KAFKA%==1 curl -s -f -L -o NUL --max-time 15 -I https://archive.apache.org/dist/kafka/3.9.0/ & if errorlevel 1 call :bad "Cannot reach archive.apache.org to download Kafka" "Check your internet connection, proxy or firewall."
if %NEED_UI%==1 curl -s -f -L -o NUL --max-time 15 -I https://github.com & if errorlevel 1 call :bad "Cannot reach github.com to download the web UI" "Check your internet connection, proxy or firewall."
call :ok "Internet check done"
exit /b 0
