@echo off
REM Downloads Kafka (if needed), extracts it, and prepares a local data folder.
setlocal
set KAFKA_VERSION=3.9.0
set SCALA_VERSION=2.13
set KAFKA_NAME=kafka_%SCALA_VERSION%-%KAFKA_VERSION%
set ARCHIVE=%KAFKA_NAME%.tgz
set ROOT=%~dp0

cd /d "%ROOT%"
REM Newer Windows has no wmic; setting heap opts makes Kafka skip its wmic check
set KAFKA_HEAP_OPTS=-Xmx1G -Xms1G

if exist kafka (
    echo Kafka folder already exists. Delete the "kafka" and "data" folders to re-run Kafka setup.
    goto :ui
)

if exist "%ARCHIVE%" (
    echo Found existing %ARCHIVE% - skipping download.
) else (
    echo Downloading %ARCHIVE% ...
    curl -L -f -o "%ARCHIVE%" https://archive.apache.org/dist/kafka/%KAFKA_VERSION%/%ARCHIVE%
    if errorlevel 1 (
        echo Download failed.
        if exist "%ARCHIVE%" del "%ARCHIVE%"
        goto :end
    )
)

echo Extracting...
tar -xzf "%ARCHIVE%"
if errorlevel 1 (
    echo Extraction failed. The archive may be incomplete or corrupt.
    echo Delete %ARCHIVE% and run this script again.
    goto :end
)
rename %KAFKA_NAME% kafka

echo Preparing local data folder...
mkdir data\kraft-logs

REM Point Kafka's log directory at our local data folder
powershell -NoProfile -Command ^
  "$p = (Resolve-Path 'data\kraft-logs').Path -replace '\\','/';" ^
  "(Get-Content 'kafka\config\kraft\server.properties') -replace '^log.dirs=.*', ('log.dirs=' + $p) | Set-Content 'kafka\config\kraft\server-local.properties'"

echo Formatting KRaft storage...
for /f %%i in ('kafka\bin\windows\kafka-storage.bat random-uuid') do set CLUSTER_ID=%%i
call kafka\bin\windows\kafka-storage.bat format -t %CLUSTER_ID% -c kafka\config\kraft\server-local.properties

echo.
echo Setup complete. The downloaded archive was kept so future setups can skip the download.
:ui
echo.
echo Preparing Kafka web UI...
call start-kafka-ui.bat --download-only

echo.
echo Installing Python library...
python -m pip install -r requirements.txt
if errorlevel 1 (
    echo.
    echo Python library install failed. Make sure Python 3.8 to 3.12 is installed and added to PATH, then run setup again.
    goto :end
)

echo.
echo All done. Next run: .\start-kafka.bat
:end
endlocal
pause
