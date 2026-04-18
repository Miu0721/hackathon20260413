import json
import os
import boto3
from decimal import Decimal

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ.get('USAGE_TABLE', 'sabori-usage'))


def _cors_response(status_code, body):
    return {
        'statusCode': status_code,
        'headers': {
            'Content-Type': 'application/json',
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Methods': 'GET,POST,OPTIONS',
            'Access-Control-Allow-Headers': 'Content-Type',
        },
        'body': json.dumps(body, ensure_ascii=False),
    }


def submit_usage(event, context):
    try:
        body = json.loads(event.get('body', '{}'))

        user_id = body.get('userId')
        usages = body.get('usages', [])

        if not user_id:
            return _cors_response(400, {'error': 'Missing userId'})

        for usage in usages:
            item = {
                'userId': user_id,
                'date': usage.get('date', ''),
                'packageName': usage.get('packageName', ''),
                'appName': usage.get('appName', ''),
                'usageTimeMinutes': int(usage.get('usageTimeMinutes', 0)),
            }
            table.put_item(Item=item)

        return _cors_response(200, {'message': f'{len(usages)} usage records saved'})

    except Exception as e:
        return _cors_response(500, {'error': str(e)})
