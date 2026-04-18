import json
import os
import base64
import boto3

bedrock = boto3.client('bedrock-runtime', region_name='us-east-1')
s3 = boto3.client('s3')

BUCKET_NAME = os.environ.get('SCREENSHOTS_BUCKET', 'sabori-screenshots')
MODEL_ID = 'us.anthropic.claude-sonnet-4-6-v1:0'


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


def analyze_screenshot(event, context):
    """スクリーンショットをVLMで分析し、SNS使用状況を判定"""
    try:
        body = json.loads(event.get('body', '{}'))
        user_id = body.get('userId')
        image_base64 = body.get('image')
        s3_key = body.get('s3Key')

        if not user_id:
            return _cors_response(400, {'error': 'Missing userId'})

        # 画像データの取得
        if image_base64:
            image_data = base64.b64decode(image_base64)
        elif s3_key:
            response = s3.get_object(Bucket=BUCKET_NAME, Key=s3_key)
            image_data = response['Body'].read()
        else:
            return _cors_response(400, {'error': 'Missing image or s3Key'})

        # Bedrock Claude VLMで分析
        response = bedrock.invoke_model(
            modelId=MODEL_ID,
            contentType='application/json',
            accept='application/json',
            body=json.dumps({
                'anthropic_version': 'bedrock-2023-05-31',
                'max_tokens': 1024,
                'messages': [
                    {
                        'role': 'user',
                        'content': [
                            {
                                'type': 'image',
                                'source': {
                                    'type': 'base64',
                                    'media_type': 'image/png',
                                    'data': base64.b64encode(image_data).decode('utf-8'),
                                },
                            },
                            {
                                'type': 'text',
                                'text': '''この画面のスクリーンショットを分析してください。
以下の情報をJSON形式で返してください：
{
  "app_detected": "検出されたアプリ名（Instagram/Twitter/TikTok/YouTube/LINE/その他/不明）",
  "is_sns": true/false（SNSアプリかどうか）,
  "activity_type": "スクロール/投稿作成/メッセージ/動画視聴/検索/その他",
  "engagement_level": "high/medium/low"（どれだけ没頭しているか）,
  "suggestion": "ユーザーへの一言アドバイス（日本語、サイのキャラクターとして）"
}
JSON以外のテキストは出力しないでください。'''
                            },
                        ],
                    }
                ],
            }),
        )

        result = json.loads(response['body'].read())
        ai_text = result['content'][0]['text']

        try:
            analysis = json.loads(ai_text)
        except json.JSONDecodeError:
            analysis = {
                'app_detected': '不明',
                'is_sns': False,
                'activity_type': 'その他',
                'engagement_level': 'low',
                'suggestion': '分析できなかったサイ...',
                'raw_response': ai_text,
            }

        return _cors_response(200, {
            'userId': user_id,
            'analysis': analysis,
        })

    except Exception as e:
        return _cors_response(500, {'error': str(e)})


def realtime_monitor(event, context):
    """リアルタイム使用パターンの分析と介入判定"""
    try:
        body = json.loads(event.get('body', '{}'))
        user_id = body.get('userId')
        usage_history = body.get('usageHistory', [])
        current_app = body.get('currentApp', '')
        session_minutes = body.get('sessionMinutes', 0)
        daily_total_minutes = body.get('dailyTotalMinutes', 0)
        limit_minutes = body.get('limitMinutes', 30)

        if not user_id:
            return _cors_response(400, {'error': 'Missing userId'})

        # AIによるパターン分析
        prompt = f'''あなたはSNS依存防止アプリ「サボり防止」のAIアシスタント（サイのキャラクター）です。
ユーザーの使用パターンを分析し、適切な介入を判断してください。

現在の状況:
- 現在使用中のアプリ: {current_app}
- 現在のセッション時間: {session_minutes}分
- 今日の合計使用時間: {daily_total_minutes}分
- 1日の制限時間: {limit_minutes}分
- 使用率: {round(daily_total_minutes / limit_minutes * 100)}%

直近の使用履歴:
{json.dumps(usage_history[-10:], ensure_ascii=False, indent=2)}

以下のJSON形式で回答してください:
{{
  "intervention_needed": true/false,
  "urgency": "none/low/medium/high/critical",
  "intervention_type": "none/gentle_reminder/strong_warning/break_suggestion/achievement_praise",
  "message": "ユーザーに送るメッセージ（サイの口調で、「〜サイ」で終わる）",
  "predicted_behavior": "このまま続けた場合の予測（日本語）",
  "health_impact": "low/medium/high"
}}
JSON以外のテキストは出力しないでください。'''

        response = bedrock.invoke_model(
            modelId=MODEL_ID,
            contentType='application/json',
            accept='application/json',
            body=json.dumps({
                'anthropic_version': 'bedrock-2023-05-31',
                'max_tokens': 512,
                'messages': [
                    {'role': 'user', 'content': prompt}
                ],
            }),
        )

        result = json.loads(response['body'].read())
        ai_text = result['content'][0]['text']

        try:
            decision = json.loads(ai_text)
        except json.JSONDecodeError:
            decision = {
                'intervention_needed': daily_total_minutes > limit_minutes,
                'urgency': 'high' if daily_total_minutes > limit_minutes else 'low',
                'intervention_type': 'strong_warning' if daily_total_minutes > limit_minutes else 'none',
                'message': 'SNSを使いすぎサイ！少し休憩するサイ！' if daily_total_minutes > limit_minutes else '今のところ大丈夫サイ！',
                'predicted_behavior': '分析中...',
                'health_impact': 'medium',
            }

        return _cors_response(200, {
            'userId': user_id,
            'decision': decision,
        })

    except Exception as e:
        return _cors_response(500, {'error': str(e)})


def upload_screenshot(event, context):
    """スクリーンショットをS3にアップロードするための署名付きURL生成"""
    try:
        body = json.loads(event.get('body', '{}'))
        user_id = body.get('userId')
        filename = body.get('filename', 'screenshot.png')

        if not user_id:
            return _cors_response(400, {'error': 'Missing userId'})

        import time
        key = f'{user_id}/{int(time.time())}_{filename}'

        presigned_url = s3.generate_presigned_url(
            'put_object',
            Params={
                'Bucket': BUCKET_NAME,
                'Key': key,
                'ContentType': 'image/png',
            },
            ExpiresIn=300,
        )

        return _cors_response(200, {
            'uploadUrl': presigned_url,
            's3Key': key,
        })

    except Exception as e:
        return _cors_response(500, {'error': str(e)})
