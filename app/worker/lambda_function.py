import json
import os
import boto3
from datetime import datetime, timezone

dynamodb = boto3.resource("dynamodb")
TABLE_NAME = os.environ["DYNAMODB_TABLE"]

def lambda_handler(event, context):
    print(event)
    table = dynamodb.Table(TABLE_NAME)
    for record in event.get("Records", []):
        body = json.loads(record["body"])
        for s3_rec in body.get("Records", []):
            key = s3_rec["s3"]["object"]["key"]
            table.put_item(Item={
                "PK": f"FILE#{key}",
                "SK": datetime.now(timezone.utc).isoformat(),
                "message": f"Procesado por Lambda: {key}",
                "status": "PROCESSED"
            })
            print(f"Procesado correctamente: {key}")
    return {"statusCode": 200}