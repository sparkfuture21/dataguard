import os
import random
import time
import uuid
from datetime import datetime, timezone

from confluent_kafka import SerializingProducer
from confluent_kafka.schema_registry import SchemaRegistryClient
from confluent_kafka.schema_registry.json_schema import JSONSerializer
from confluent_kafka.serialization import StringSerializer
from dotenv import load_dotenv

TOPIC = "dataguard-raw-events"
NULL_RATE = 0.18


def build_event(fault: bool) -> dict:
    customer = None if fault and random.random() < NULL_RATE else f"cust-{random.randint(1, 5000)}"
    return {
        "event_id": str(uuid.uuid4()),
        "table_id": "orders",
        "order_id": f"order-{random.randint(100000, 999999)}",
        "customer_id": customer,
        "amount": round(random.uniform(5, 500), 2),
        "currency": random.choice(["INR", "USD", "EUR"]),
        "order_ts": datetime.now(timezone.utc).isoformat(timespec="milliseconds"),
        "producer_version": "v2.4.1" if fault else "v2.4.0",
    }


def need(name: str) -> str:
    v = os.environ.get(name)
    if not v:
        raise SystemExit(f"Missing {name}. Run ./deploy.sh (writes .env) or export it.")
    return v


def main():
    load_dotenv()
    sr = SchemaRegistryClient({
        "url": need("CONFLUENT_SCHEMA_REGISTRY_URL"),
        "basic.auth.user.info": f"{need('CONFLUENT_SCHEMA_REGISTRY_API_KEY')}:{need('CONFLUENT_SCHEMA_REGISTRY_API_SECRET')}",
    })
    schema_str = sr.get_latest_version(f"{TOPIC}-value").schema.schema_str
    serializer = JSONSerializer(
        schema_str, sr,
        conf={"auto.register.schemas": False, "use.latest.version": True},
    )
    producer = SerializingProducer({
        "bootstrap.servers": need("CONFLUENT_BOOTSTRAP_SERVERS"),
        "security.protocol": "SASL_SSL",
        "sasl.mechanisms": "PLAIN",
        "sasl.username": need("CONFLUENT_API_KEY"),
        "sasl.password": need("CONFLUENT_API_SECRET"),
        "key.serializer": StringSerializer("utf_8"),
        "value.serializer": serializer,
    })

    fault = os.environ.get("DATAFAULT_MODE") == "null_customer"
    print(f"Producing to {TOPIC} (fault={'null_customer' if fault else 'none'}). Ctrl+C to stop.")
    try:
        while True:
            e = build_event(fault)
            producer.produce(TOPIC, key=e["order_id"], value=e,
                             on_delivery=lambda err, m: err and print("delivery failed:", err))
            producer.poll(0)
            time.sleep(0.25)
    except KeyboardInterrupt:
        producer.flush()


if __name__ == "__main__":
    main()
