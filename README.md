## About This Project

This project helps you set up Apache Kafka on your Windows machine and learn it through practical, hands-on examples.

What we will do:
- Download and set up Kafka and its web UI
- Create a Kafka topic
- Run a sample **producer** that sends random food orders to Kafka
- Run a sample **consumer** that reads those orders

## Prerequisites

- Windows 10 (version 1803 or newer) or 11
- Git
- Java 21
- Python 3.8 to 3.12 (tick **Add python.exe to PATH** when installing)
- Internet on first run (about 250 MB download)
- Free ports 9092, 9093 and 8099

## Step-by-Step Instructions

**<ins>Terminal 1</ins>**

**Step 1:** Create a new empty folder with a short path and no spaces, for example `D:\kafka`.

**Step 2:** Open a terminal in that folder: in File Explorer, click the address bar, type `cmd` and press Enter.

**Step 3:** Run `git clone https://github.com/sleekdata/kafka-quickstart.git .` (keep the dot at the end).

**Step 4:** Run `.\check-prereqs.bat`

**Step 5:** Run `.\setup-kafka.bat`

**Step 6:** Run `.\start-kafka.bat` and leave this terminal running.

<br>

**<ins>Terminal 2</ins>**

Opens automatically when you run Step 6. It runs the Kafka web UI, so don't close it.

<br>

**<ins>Terminal 3</ins>**

**Step 7:** Keep Terminals 1 and 2 running and open a new terminal in `D:\kafka` the same way.

**Step 8:** Run `.\create-topic.bat`

**Step 9:** Run `python payment-service\payment_requested_consumer.py` and leave it running.

<br>

**<ins>Terminal 4</ins>**

**Step 10:** Keep Terminals 1, 2 and 3 running and open another new terminal in `D:\kafka`.

**Step 11:** Run `python order-service\payment_requested_producer.py`

**Note:** Steps 1 to 5 are one-time. Next time, start at Step 6. Step 8 is also only needed once, because the topic is kept.


---

## Usage

This repo is the property of Sleek Data and is free for personal use. Reusing it to create other public content without prior approval is prohibited.

Visit our channel for more content on Data Engineering, Data Architecture, Data Science, Artificial Intelligence (AI), and Machine Learning (ML): [youtube.com/@sleekdata](https://www.youtube.com/@sleekdata)