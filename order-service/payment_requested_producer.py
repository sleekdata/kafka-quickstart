"""Order Service: continuously publishes PaymentRequested events to the
payment-request topic, one every 1-5 seconds (random). Ctrl+C to stop."""
import json
import random
import time
from datetime import datetime, timezone
from pathlib import Path
import os

from kafka import KafkaProducer

BOOTSTRAP_SERVERS = "localhost:9092"
TOPIC = "payment-request"
MIN_DELAY_SECONDS = 1
MAX_DELAY_SECONDS = 5

# The last order number is saved here so numbering continues across restarts.
# Delete this file to start again from ORD-0001.
SEQUENCE_FILE = Path(__file__).with_name("order_sequence.txt")

MENU = [
    ("Margherita Pizza", ["Small", "Medium", "Large"], 8.00),
    ("Pepperoni Pizza", ["Small", "Medium", "Large"], 9.50),
    ("Veggie Burger", ["Regular"], 7.25),
    ("Chicken Wrap", ["Regular"], 6.75),
    ("Caesar Salad", ["Regular", "Large"], 6.00),
    ("Coca-Cola", ["Regular", "Large"], 2.50),
    ("Garlic Bread", ["Regular"], 3.50),
]


def random_order_items():
    items = []
    for name, sizes, price in random.sample(MENU, k=random.randint(1, 3)):
        items.append({
            "name": name,
            "size": random.choice(sizes),
            "qty": random.randint(1, 2),
            "unitPrice": price,
        })
    return items


def load_last_sequence():
    try:
        return int(SEQUENCE_FILE.read_text().strip())
    except (FileNotFoundError, ValueError):
        return 0


def save_sequence(n):
    SEQUENCE_FILE.write_text(str(n))


def build_event(order_number):
    items = random_order_items()
    amount = round(sum(i["qty"] * i["unitPrice"] for i in items), 2)
    return {
        "eventType": "PaymentRequested",
        "orderNumber": order_number,
        "orderId": f"ORD-{order_number:04d}",
        "items": items,
        "amount": amount,
        "currency": "USD",
        "timestamp": datetime.now(timezone.utc).isoformat(),
    }


def main():
    os.system("title Producer - Order Service")
    producer = KafkaProducer(
        bootstrap_servers=BOOTSTRAP_SERVERS,
        value_serializer=lambda v: json.dumps(v).encode("utf-8"),
    )
    order_number = load_last_sequence()
    print(f"Order Service publishing to '{TOPIC}' every "
          f"{MIN_DELAY_SECONDS}-{MAX_DELAY_SECONDS}s, next order is "
          f"ORD-{order_number + 1:04d}... (Ctrl+C to stop)")

    try:
        while True:
            order_number += 1
            event = build_event(order_number)
            metadata = producer.send(TOPIC, value=event).get(timeout=10)
            save_sequence(order_number)
            summary = ", ".join(f"{i['qty']}x {i['name']} ({i['size']})" for i in event["items"])
            print(f"[{datetime.now():%H:%M:%S.%f}"[:-3] + f"] SENT {event['orderId']}: {summary} "
                  f"= ${event['amount']:.2f}  | offset={metadata.offset}")
            time.sleep(random.uniform(MIN_DELAY_SECONDS, MAX_DELAY_SECONDS))
    except KeyboardInterrupt:
        print("\nStopping.")
    finally:
        producer.flush()
        producer.close()


if __name__ == "__main__":
    main()
