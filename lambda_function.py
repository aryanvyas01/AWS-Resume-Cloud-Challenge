import json
import boto3

# Initialize the DynamoDB resource
dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table('cloud-resume-visitor-count')

def lambda_handler(event, context):
    # Update the item in the table: add 1 to the current count
    response = table.update_item(
        Key={
            'id': 'visitors'
        },
        UpdateExpression='ADD #c :val',
        ExpressionAttributeNames={
            '#c': 'count'
        },
        ExpressionAttributeValues={
            ':val': 1
        },
        ReturnValues='UPDATED_NEW'
    )
    
    # Retrieve the new count
    new_count = response['Attributes']['count']
    
    # Return the count to the frontend
    return {
        'statusCode': 200,
        'headers': {
            'Access-Control-Allow-Origin': '*', # Allows your website to call this API
            'Access-Control-Allow-Headers': 'Content-Type',
            'Access-Control-Allow-Methods': 'OPTIONS,POST,GET'
        },
        'body': json.dumps({'count': int(new_count)})
    }