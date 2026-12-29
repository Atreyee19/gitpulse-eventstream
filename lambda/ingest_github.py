import json
import urllib.request
from datetime import datetime, timezone
import boto3

s3 = boto3.client("s3")

BUCKET_NAME = "gitpulse-777910569870-aps1"
GITHUB_EVENTS_URL = "https://api.github.com/events"

def lambda_handler(event, context):
    # Fetch public GitHub events with a User-Agent header (required by GitHub API)
    req = urllib.request.Request(
        GITHUB_EVENTS_URL,
        headers={"User-Agent": "gitpulse-eventstream-ingestion"}
    )
    with urllib.request.urlopen(req, timeout=15) as response:
        payload = json.loads(response.read().decode("utf-8"))

    # Partition raw JSON in S3 by UTC date
    now = datetime.now(timezone.utc)
    dt = now.strftime("%Y-%m-%d")
    ts = now.strftime("%Y%m%d_%H%M%S")
    s3_key = f"bronze/github_events/dt={dt}/events_{ts}.json"

    # Write raw JSON payload to the Bronze layer
    s3.put_object(
        Bucket=BUCKET_NAME,
        Key=s3_key,
        Body=json.dumps(payload),
        ContentType="application/json"
    )

    return {
        "statusCode": 200,
        "body": json.dumps({
            "message": "Ingested GitHub events",
            "event_count": len(payload),
            "s3_key": s3_key
        })
    }
