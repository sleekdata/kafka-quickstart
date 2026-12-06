@echo off
REM Creates the payment-request topic (Kafka must be running).
cd /d "%~dp0"
REM Newer Windows has no wmic; setting heap opts makes Kafka skip its wmic check
set KAFKA_HEAP_OPTS=-Xmx1G -Xms1G
call kafka\bin\windows\kafka-topics.bat --create --if-not-exists ^
  --topic payment-request ^
  --bootstrap-server localhost:9092 ^
  --partitions 1 --replication-factor 1
echo.
call kafka\bin\windows\kafka-topics.bat --list --bootstrap-server localhost:9092
pause
