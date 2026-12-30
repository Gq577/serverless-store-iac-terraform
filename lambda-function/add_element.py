import json
import os
import re
from datetime import datetime, timezone
import boto3
from botocore.exceptions import ClientError

REGION = os.getenv("AWS_REGION", "eu-north-1")
TABLE_NAME = os.getenv("TABLE_NAME", "ASL-data-base")

dynamodb = boto3.resource("dynamodb", region_name=REGION)
table = dynamodb.Table(TABLE_NAME)


def slugify(value: str) -> str:
    cleaned = re.sub(r"[^A-Za-z0-9]+", "#", value.strip().upper())
    return cleaned.strip("#")


def lambda_handler(event, context):
    try:
        body = event.get("body")
        if isinstance(body, str):
            payload = json.loads(body)
        elif isinstance(body, dict):
            payload = body
        else:
            payload = event or {}

        # إما تمرير PK و SK مباشرة، أو بناؤهما من store و product
        pk = payload.get("PK")
        sk = payload.get("SK")

        if not pk and payload.get("store"):
            pk = f"STORE#{slugify(payload['store'])}"

        if not sk and payload.get("product"):
            sk = f"PRODUCT#{slugify(payload['product'])}"

        if not pk or not sk:
            return {
                "statusCode": 400,
                "headers": {"Content-Type": "application/json"},
                "body": json.dumps({
                    "error": "PK and SK are required (or provide store and product)"
                }),
            }

        reserved = {"PK", "SK", "store", "product"}
        item = {
            "PK": pk,
            "SK": sk,
            "createdAt": datetime.now(timezone.utc).isoformat(),
            **{k: v for k, v in payload.items() if k not in reserved and v is not None},
        }

        table.put_item(Item=item)

        return {
            "statusCode": 201,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({
                "message": "Item added successfully",
                "table": TABLE_NAME,
                "region": REGION,
                "item": item,
            }, ensure_ascii=False),
        }

    except ClientError as e:
        return {
            "statusCode": 500,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({
                "error": "DynamoDB error",
                "details": e.response["Error"]["Message"],
            }, ensure_ascii=False),
        }
    except Exception as e:
        return {
            "statusCode": 400,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps({"error": str(e)}, ensure_ascii=False),
        }