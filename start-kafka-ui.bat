@echo off
REM Starts Kafbat UI (web interface for Kafka) at http://localhost:8099
REM Downloads the jar automatically on first run (~140 MB).
REM Use "start-kafka-ui.bat --download-only" to just fetch it.
setlocal
set UI_VERSION=1.4.2
set UI_JAR=api-v%UI_VERSION%.jar
cd /d "%~dp0"

if not exist kafka-ui mkdir kafka-ui

REM Create the UI config (points the UI at our local Kafka) if it is missing
if not exist kafka-ui\application.yml (
    (
        echo kafka:
        echo   clusters:
        echo     - name: local
        echo       bootstrapServers: localhost:9092
    ) > kafka-ui\application.yml
)

if exist "kafka-ui\%UI_JAR%" (
    echo Found existing %UI_JAR% - skipping download.
) else (
    echo Downloading Kafbat UI %UI_VERSION% ...
    curl -L -f -o "kafka-ui\%UI_JAR%" https://github.com/kafbat/kafka-ui/releases/download/v%UI_VERSION%/%UI_JAR%
    if errorlevel 1 (
        echo Download failed.
        if exist "kafka-ui\%UI_JAR%" del "kafka-ui\%UI_JAR%"
        exit /b 1
    )
)

if /i "%~1"=="--download-only" exit /b 0

REM Kafbat UI 1.4.x needs Java 21+ (1.5.x needs Java 25)
set JV=
for /f "tokens=3" %%v in ('java -version 2^>^&1 ^| findstr /i "version"') do if not defined JV set JV=%%~v
for /f "delims=." %%m in ("%JV%") do set JMAJOR=%%m
if "%JMAJOR%"=="" set JMAJOR=0
if %JMAJOR% LSS 21 (
    if "%JV%"=="" (echo Java was not found.) else (echo Kafbat UI needs Java 21 or newer. Found: %JV%)
    echo Install Java 21, e.g. from https://adoptium.net  or:  winget install EclipseAdoptium.Temurin.21.JDK
    pause
    exit /b 1
)

pushd kafka-ui
java -Dserver.port=8099 -Dspring.config.additional-location=application.yml -jar "%UI_JAR%"
popd
endlocal
