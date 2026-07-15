import os
import json
import boto3
from datetime import datetime

rds = boto3.client('rds')
sqs = boto3.client('sqs')
lambda_client = boto3.client('lambda')

WORKER_QUEUE_URL = os.environ['WORKER_QUEUE_URL']
WORKER_LAMBDA_ARN = os.environ['WORKER_LAMBDA_ARN']
MAX_CONCURRENT_WORKERS = int(os.environ.get('MAX_CONCURRENT_WORKERS', 50))

def handler(event, context):
    """
    Main orchestrator Lambda that:
    1. Discovers RDS instances (all or specific)
    2. If >5 instances, fan out to SQS
    3. If <=5 instances, invoke worker directly
    """
    
    # Check if specific instance requested
    db_instance_id = event.get('DBInstanceIdentifier')
    
    if db_instance_id:
        # Single instance mode
        instances = [db_instance_id]
    else:
        # Discovery mode - get all instances
        instances = discover_instances()
    
    print(f"Found {len(instances)} instance(s) to process")
    
    if len(instances) > 5:
        # Fan out to SQS for parallel processing
        return fan_out_to_sqs(instances)
    else:
        # Process directly with worker Lambda
        return process_directly(instances)

def discover_instances():
    """Discover all RDS instances in the account"""
    instances = []
    paginator = rds.get_paginator('describe_db_instances')
    
    for page in paginator.paginate():
        for db in page['DBInstances']:
            instances.append(db['DBInstanceIdentifier'])
    
    return instances

def fan_out_to_sqs(instances):
    """Send instances to SQS for distributed processing"""
    messages = []
    
    for i, instance_id in enumerate(instances):
        messages.append({
            'Id': str(i),
            'MessageBody': json.dumps({
                'DBInstanceIdentifier': instance_id
            })
        })
        
        # Send in batches of 10 (SQS limit)
        if len(messages) == 10:
            sqs.send_message_batch(
                QueueUrl=WORKER_QUEUE_URL,
                Entries=messages
            )
            messages = []
    
    # Send remaining messages
    if messages:
        sqs.send_message_batch(
            QueueUrl=WORKER_QUEUE_URL,
            Entries=messages
        )
    
    return {
        'statusCode': 200,
        'body': json.dumps({
            'message': f'Queued {len(instances)} instances for processing',
            'mode': 'distributed',
            'instances': len(instances)
        })
    }

def process_directly(instances):
    """Invoke worker Lambda directly for small batches"""
    results = []
    
    for instance_id in instances:
        response = lambda_client.invoke(
            FunctionName=WORKER_LAMBDA_ARN,
            InvocationType='Event',  # Async
            Payload=json.dumps({
                'Records': [{
                    'body': json.dumps({
                        'DBInstanceIdentifier': instance_id
                    })
                }]
            })
        )
        results.append({
            'instance': instance_id,
            'status': 'invoked'
        })
    
    return {
        'statusCode': 200,
        'body': json.dumps({
            'message': f'Invoked worker for {len(instances)} instances',
            'mode': 'direct',
            'results': results
        })
    }
