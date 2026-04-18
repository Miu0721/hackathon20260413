import json
import os
import boto3

sns_client = boto3.client('sns')
dynamodb = boto3.resource('dynamodb')

PLATFORM_APP_ARN = os.environ.get('PLATFORM_APP_ARN', '')
TOPIC_ARN = os.environ.get('TOPIC_ARN', '')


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


def register_device(event, context):
    """FCMトークンをSNSプラットフォームエンドポイントとして登録"""
    try:
        body = json.loads(event.get('body', '{}'))
        token = body.get('token')
        user_id = body.get('userId')
        platform = body.get('platform', 'android')

        if not token or not user_id:
            return _cors_response(400, {'error': 'Missing token or userId'})

        response = sns_client.create_platform_endpoint(
            PlatformApplicationArn=PLATFORM_APP_ARN,
            Token=token,
            CustomUserData=user_id,
            Attributes={
                'Enabled': 'true',
            },
        )

        endpoint_arn = response['EndpointArn']

        # DynamoDBにエンドポイントを保存
        table = dynamodb.Table(os.environ.get('DEVICES_TABLE', 'sabori-devices'))
        table.put_item(Item={
            'userId': user_id,
            'endpointArn': endpoint_arn,
            'token': token,
            'platform': platform,
        })

        return _cors_response(200, {
            'message': 'Device registered',
            'endpointArn': endpoint_arn,
        })

    except Exception as e:
        return _cors_response(500, {'error': str(e)})


def send_notification(event, context):
    """特定ユーザーにプッシュ通知を送信"""
    try:
        body = json.loads(event.get('body', '{}'))
        user_id = body.get('userId')
        title = body.get('title', 'サイからの通知 🦏')
        message = body.get('message', 'SNSを使いすぎサイ！')
        data = body.get('data', {})

        if not user_id:
            return _cors_response(400, {'error': 'Missing userId'})

        # ユーザーのエンドポイントを取得
        table = dynamodb.Table(os.environ.get('DEVICES_TABLE', 'sabori-devices'))
        response = table.get_item(Key={'userId': user_id})

        if 'Item' not in response:
            return _cors_response(404, {'error': 'Device not found'})

        endpoint_arn = response['Item']['endpointArn']

        # FCMメッセージを構築
        fcm_payload = json.dumps({
            'GCM': json.dumps({
                'notification': {
                    'title': title,
                    'body': message,
                    'sound': 'default',
                    'click_action': 'FLUTTER_NOTIFICATION_CLICK',
                },
                'data': {
                    'type': 'rhino_alert',
                    **data,
                },
            })
        })

        sns_client.publish(
            TargetArn=endpoint_arn,
            Message=fcm_payload,
            MessageStructure='json',
        )

        return _cors_response(200, {'message': 'Notification sent'})

    except Exception as e:
        return _cors_response(500, {'error': str(e)})


def send_broadcast(event, context):
    """全ユーザーにブロードキャスト通知（日次レポートなど）"""
    try:
        body = json.loads(event.get('body', '{}'))
        title = body.get('title', '📊 日次レポートサイ！')
        message = body.get('message', '今日のSNS使用状況を確認しましょう')

        if not TOPIC_ARN:
            return _cors_response(500, {'error': 'TOPIC_ARN not configured'})

        fcm_payload = json.dumps({
            'GCM': json.dumps({
                'notification': {
                    'title': title,
                    'body': message,
                    'sound': 'default',
                },
                'data': {
                    'type': 'daily_report',
                },
            })
        })

        sns_client.publish(
            TopicArn=TOPIC_ARN,
            Message=fcm_payload,
            MessageStructure='json',
        )

        return _cors_response(200, {'message': 'Broadcast sent'})

    except Exception as e:
        return _cors_response(500, {'error': str(e)})


def usage_alert_trigger(event, context):
    """DynamoDBストリームから使用時間超過を検知して通知"""
    for record in event.get('Records', []):
        if record['eventName'] != 'MODIFY':
            continue

        new_image = record['dynamodb'].get('NewImage', {})
        user_id = new_image.get('userId', {}).get('S', '')
        total_minutes = int(new_image.get('totalMinutes', {}).get('N', '0'))
        limit_minutes = int(new_image.get('limitMinutes', {}).get('N', '30'))

        if total_minutes > limit_minutes:
            over_minutes = total_minutes - limit_minutes
            send_notification({
                'body': json.dumps({
                    'userId': user_id,
                    'title': 'SNS使いすぎサイ！🦏💢',
                    'message': f'{over_minutes}分超過してるサイ！スマホを置くサイ！',
                    'data': {'overMinutes': str(over_minutes)},
                })
            }, context)

    return {'statusCode': 200}
