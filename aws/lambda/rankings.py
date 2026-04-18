import json
import os
import boto3
from decimal import Decimal

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ.get('RANKINGS_TABLE', 'sabori-rankings'))


class DecimalEncoder(json.JSONEncoder):
    def default(self, o):
        if isinstance(o, Decimal):
            return float(o)
        return super().default(o)


def _cors_response(status_code, body):
    return {
        'statusCode': status_code,
        'headers': {
            'Content-Type': 'application/json',
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Methods': 'GET,POST,OPTIONS',
            'Access-Control-Allow-Headers': 'Content-Type',
        },
        'body': json.dumps(body, cls=DecimalEncoder, ensure_ascii=False),
    }


def get_rankings(event, context):
    params = event.get('queryStringParameters') or {}
    sort_by = params.get('sortBy', 'efficiencyScore')

    try:
        response = table.scan()
        items = response.get('Items', [])

        if sort_by == 'weeklyTotalMinutes':
            items.sort(key=lambda x: int(x.get('weeklyTotalMinutes', 9999)))
        elif sort_by == 'streakDays':
            items.sort(key=lambda x: int(x.get('streakDays', 0)), reverse=True)
        else:
            items.sort(key=lambda x: float(x.get('efficiencyScore', 0)), reverse=True)

        return _cors_response(200, items)

    except Exception as e:
        return _cors_response(500, {'error': str(e)})


def submit_ranking(event, context):
    try:
        body = json.loads(event.get('body', '{}'))

        required_fields = ['userId', 'displayName', 'weeklyTotalMinutes', 'streakDays', 'efficiencyScore']
        for field in required_fields:
            if field not in body:
                return _cors_response(400, {'error': f'Missing field: {field}'})

        item = {
            'userId': body['userId'],
            'displayName': body['displayName'],
            'weeklyTotalMinutes': int(body['weeklyTotalMinutes']),
            'streakDays': int(body['streakDays']),
            'efficiencyScore': Decimal(str(body['efficiencyScore'])),
        }

        table.put_item(Item=item)

        return _cors_response(200, {'message': 'Ranking submitted successfully'})

    except Exception as e:
        return _cors_response(500, {'error': str(e)})
