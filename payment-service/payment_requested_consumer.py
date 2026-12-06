"""Payment Service: continuously consumes PaymentRequested events from the
payment-request topic and 'processes' each payment. Ctrl+C to stop."""
import json
from datetime import datetime
import os

from kafka import KafkaConsumer

BOOTSTRAP_SERVERS = "localhost:9092"
TOPIC = "payment-request"


def main():
    os.system("title Consumer - Payment Service")
    consumer = KafkaConsumer(
        TOPIC,
        bootstrap_servers=BOOTSTRAP_SERVERS,
        group_id="payment-service",
        auto_offset_reset="earliest",  # read from the start; Kafka keeps messages after they're read
        value_deserializer=lambda v: json.loads(v.decode("utf-8")),
    )

    print(f"Payment Service listening on '{TOPIC}'... (Ctrl+C to stop)")
    try:
        for message in consumer:  # blocks and waits for new messages
            event = message.value
            summary = ", ".join(f"{i['qty']}x {i['name']} ({i['size']})" for i in event["items"])
            print(f"[{datetime.now():%H:%M:%S.%f}"[:-3] + f"] RECEIVED {event['orderId']} "
                  f"| offset={message.offset}")
            print(f"    items:  {summary}")
            print(f"    amount: ${event['amount']:.2f} {event['currency']}  -> payment processed")
    except KeyboardInterrupt:
        print("\nStopping.")
    finally:
        consumer.close()


if __name__ == "__main__":
    main()
