
import json
import os
import boto3
import base64

lambda_client = boto3.client("lambda")

WORKER_FUNCTION_NAME = os.environ["WORKER_FUNCTION_NAME"]
WEBHOOK_SECRET = os.environ["WEBHOOK_SECRET"]


def response(status_code, body):
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json"
        },
        "body": json.dumps(body, ensure_ascii=False)
    }


def lambda_handler(event, context):

    # URLに含まれる秘密文字列を確認
    path_parameters = event.get("pathParameters") or {}
    received_secret = path_parameters.get("secret")

    print("describe event")
    print(event)

    if received_secret != WEBHOOK_SECRET:
        print("Invalid webhook secret")
        return response(403, {"message": "Forbidden"})

    # リクエストボディ取得
    body = event.get("body") or ""

    if event.get("isBase64Encoded"):
        body = base64.b64decode(body).decode("utf-8")

    try:
        payload = json.loads(body)
    except json.JSONDecodeError:
        return response(400, {"message": "Invalid JSON"})

    print("===== Backlog Webhook Received =====")
    print(json.dumps(payload, ensure_ascii=False))

    # Analyzer Lambdaを非同期実行
    lambda_client.invoke(
        FunctionName=WORKER_FUNCTION_NAME,
        InvocationType="Event",
        Payload=json.dumps(payload, ensure_ascii=False).encode("utf-8")
    )

    return response(202, {
        "message": "Analysis started"
    })
