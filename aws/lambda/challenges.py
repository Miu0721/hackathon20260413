import json
import os
import boto3

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ.get('CHALLENGES_TABLE', 'sabori-challenges'))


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


def submit_challenge(event, context):
    try:
        body = json.loads(event.get('body', '{}'))

        user_id = body.get('userId')
        if not user_id:
            return _cors_response(400, {'error': 'Missing userId'})

        item = {
            'userId': user_id,
            'challengeId': body.get('id', ''),
            'title': body.get('title', ''),
            'targetTimeMinutes': int(body.get('targetTimeMinutes', 0)),
            'date': body.get('date', ''),
            'isAchieved': body.get('isAchieved', False),
        }

        table.put_item(Item=item)

        return _cors_response(200, {'message': 'Challenge saved'})

    except Exception as e:
        return _cors_response(500, {'error': str(e)})
