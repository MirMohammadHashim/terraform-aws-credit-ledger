import json
import os
import uuid
from datetime import datetime, timezone
from decimal import Decimal

import boto3
from boto3.dynamodb.conditions import Key

table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def reply(status, body):
    return {"statusCode": status, "body": json.dumps(body, default=float)}


def lambda_handler(event, context):
    route = event["routeKey"]
    customer = event["pathParameters"]["customer_id"]

    # Add an entry
    if route == "POST /customers/{customer_id}/entries":
        data = json.loads(event["body"])

        if data.get("type") not in ("credit", "debit"):
            return reply(400, {"error": "type must be credit or debit"})

        amount = Decimal(str(data.get("amount", 0)))
        if amount <= 0:
            return reply(400, {"error": "amount must be more than 0"})

        now = datetime.now(timezone.utc).isoformat()
        item = {
            "customer_id": customer,
            "entry_id": now + "#" + uuid.uuid4().hex[:6],
            "type": data["type"],
            "amount": amount,
            "note": data.get("note", ""),
        }
        table.put_item(Item=item)
        return reply(201, item)

    # Show all entries and the balance
    if route == "GET /customers/{customer_id}/entries":
        result = table.query(KeyConditionExpression=Key("customer_id").eq(customer))
        entries = result["Items"]

        balance = Decimal("0")
        for e in entries:
            if e["type"] == "credit":
                balance += e["amount"]
            else:
                balance -= e["amount"]

        return reply(200, {"customer": customer, "balance": balance, "entries": entries})

    return reply(404, {"error": "route not found"})