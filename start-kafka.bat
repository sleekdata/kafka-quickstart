@echo off
REM Starts a single-node Kafka broker (KRaft mode, no ZooKeeper),
REM plus the Kafka web UI in a second window, and opens it in your browser once it is ready.
REM Keep this window open while using Kafka. Press Ctrl+C to stop.
cd /d "%~dp0"
REM Newer Windows has no wmic; setting heap opts makes Kafka skip its wmic check
set KAFKA_HEAP_OPTS=-Xmx1G -Xms1G
if not exist kafka (
    echo Kafka not found. Run setup-kafka.bat first.
    pause
    exit /b 1
)

REM Web UI in its own window (stays open so errors are visible)
start "Kafka UI" cmd /k start-kafka-ui.bat
REM Open the browser only once port 8099 is actually accepting connections (waits up to 3 min)
start "" /min powershell -NoProfile -Command "for($i=0;$i -lt 90;$i++){ try{ (New-Object Net.Sockets.TcpClient('localhost',8099)).Close(); Start-Process 'http://localhost:8099'; break }catch{ Start-Sleep 2 } }"

call kafka\bin\windows\kafka-server-start.bat kafka\config\kraft\server-local.properties