import os
import json
import re
import boto3
from datetime import datetime
from db_connector import DatabaseConnector

s3 = boto3.client('s3')
rds = boto3.client('rds')
secrets = boto3.client('secretsmanager')

SCRIPTS_BUCKET = os.environ['SCRIPTS_BUCKET']
ARTIFACTS_BUCKET = os.environ['ARTIFACTS_BUCKET']
DB_USERNAME = os.environ['DB_USERNAME']
DB_PASSWORD_SECRET_ARN = os.environ['DB_PASSWORD_SECRET_ARN']

# Regex to parse forensic directives from SQL comments
# Matches: /* forensic_query_type=xxx */ or /* forensic_query_type=xxx, forensic_database=yyy */
DIRECTIVE_RE = re.compile(
    r'/\*\s*forensic_query_type\s*=\s*(\w+)'
    r'(?:\s*,\s*forensic_database\s*=\s*(\w+))?\s*\*/'
)


def parse_directive(script_content):
    """Parse forensic directives from SQL script comments.
    
    Returns (query_type, target_database):
        ('global', None)    — run on default connection
        ('database', 'all') — run on every database
        ('database', name)  — run on specific database
        (None, None)        — no directive found, treat as global
    """
    match = DIRECTIVE_RE.search(script_content)
    if not match:
        return (None, None)
    return (match.group(1).lower(), match.group(2).lower() if match.group(2) else None)

def handler(event, context):
    """
    Worker Lambda that processes individual RDS instances
    Triggered by SQS or direct invocation
    """
    
    # Get database password from Secrets Manager
    db_password = get_secret(DB_PASSWORD_SECRET_ARN)
    
    results = []
    
    # Process each record from SQS
    for record in event['Records']:
        body = json.loads(record['body'])
        db_instance_id = body['DBInstanceIdentifier']
        
        try:
            result = process_instance(db_instance_id, DB_USERNAME, db_password)
            results.append(result)
        except Exception as e:
            print(f"Error processing {db_instance_id}: {str(e)}")
            results.append({
                'instance': db_instance_id,
                'status': 'error',
                'error': str(e)
            })
    
    return {
        'statusCode': 200,
        'body': json.dumps(results)
    }

def get_secret(secret_arn):
    """Retrieve database password from Secrets Manager"""
    response = secrets.get_secret_value(SecretId=secret_arn)
    
    if 'SecretString' in response:
        secret = json.loads(response['SecretString'])
        return secret.get('password', response['SecretString'])
    
    return response['SecretBinary']

def process_instance(db_instance_id, username, password):
    """Process a single RDS instance"""
    
    # Get instance details
    response = rds.describe_db_instances(DBInstanceIdentifier=db_instance_id)
    db_instance = response['DBInstances'][0]
    
    endpoint = db_instance['Endpoint']['Address']
    port = db_instance['Endpoint']['Port']
    engine = db_instance['Engine'].lower()
    
    print(f"Processing {db_instance_id} - Engine: {engine}, Endpoint: {endpoint}:{port}")
    
    # Determine engine type and script prefix
    engine_prefix = get_engine_prefix(engine)
    
    # Get SQL scripts from S3
    scripts = get_scripts(engine_prefix)
    
    if not scripts:
        return {
            'instance': db_instance_id,
            'status': 'skipped',
            'reason': f'No scripts found for engine: {engine}'
        }
    
    # Connect to database
    connector = DatabaseConnector(engine, endpoint, port, username, password)
    
    # For PostgreSQL, get list of databases upfront for database-scoped queries
    pg_databases = connector.get_postgres_databases() if connector.db_type == 'postgres' else []
    
    # Execute scripts and collect results
    timestamp = datetime.utcnow().strftime('%Y-%m-%d_%H-%M-%S')
    output_prefix = f"{db_instance_id}/{timestamp}"
    
    script_results = []
    for script_name, script_content in scripts:
        try:
            # Parse forensic directives from the script
            query_type, target_db = parse_directive(script_content)
            
            if query_type == 'database' and connector.db_type == 'postgres':
                if target_db == 'all':
                    databases = pg_databases
                elif target_db:
                    databases = [target_db]
                else:
                    raise ValueError(
                        f"forensic_query_type=database requires forensic_database=all "
                        f"or forensic_database=<name> in {script_name}"
                    )
                
                # Run against each target database
                for dbname in databases:
                    try:
                        connector.reconnect_to_database(dbname)
                        result = connector.execute_script(script_content)
                        
                        # Append _dbname before .json in the output filename
                        base = script_name
                        output_key = f"{output_prefix}/{base}_{dbname}.json"
                        s3.put_object(
                            Bucket=ARTIFACTS_BUCKET,
                            Key=output_key,
                            Body=json.dumps({
                                'script': script_name,
                                'database': dbname,
                                'execution_time': datetime.utcnow().isoformat(),
                                'duration_seconds': result['duration'],
                                'rows_returned': len(result['data']),
                                'columns': result['columns'],
                                'data': result['data']
                            }, indent=2),
                            ContentType='application/json'
                        )
                        
                        script_results.append({
                            'script': script_name,
                            'database': dbname,
                            'status': 'success',
                            'rows': len(result['data']),
                            's3_key': output_key
                        })
                    except Exception as e:
                        print(f"Error executing {script_name} on database {dbname}: {str(e)}")
                        script_results.append({
                            'script': script_name,
                            'database': dbname,
                            'status': 'error',
                            'error': str(e)
                        })
                
                # Reconnect back to default postgres database for subsequent scripts
                connector.reconnect_to_database('postgres')
            else:
                # Global query or non-postgres engine — run once as before
                result = connector.execute_script(script_content)
                
                output_key = f"{output_prefix}/{script_name}.json"
                s3.put_object(
                    Bucket=ARTIFACTS_BUCKET,
                    Key=output_key,
                    Body=json.dumps({
                        'script': script_name,
                        'execution_time': datetime.utcnow().isoformat(),
                        'duration_seconds': result['duration'],
                        'rows_returned': len(result['data']),
                        'columns': result['columns'],
                        'data': result['data']
                    }, indent=2),
                    ContentType='application/json'
                )
                
                script_results.append({
                    'script': script_name,
                    'status': 'success',
                    'rows': len(result['data']),
                    's3_key': output_key
                })
            
        except Exception as e:
            print(f"Error executing {script_name}: {str(e)}")
            script_results.append({
                'script': script_name,
                'status': 'error',
                'error': str(e)
            })
    
    # Store metadata
    metadata = {
        'db_instance_id': db_instance_id,
        'engine': engine,
        'endpoint': endpoint,
        'port': port,
        'timestamp': timestamp,
        'scripts_executed': len(script_results),
        'results': script_results
    }
    
    s3.put_object(
        Bucket=ARTIFACTS_BUCKET,
        Key=f"{output_prefix}/metadata.json",
        Body=json.dumps(metadata, indent=2),
        ContentType='application/json'
    )
    
    connector.close()
    
    return {
        'instance': db_instance_id,
        'status': 'success',
        'scripts_executed': len(script_results),
        'output_prefix': output_prefix
    }

def get_engine_prefix(engine):
    """Map RDS engine to S3 script prefix"""
    if 'mysql' in engine or 'mariadb' in engine:
        return 'mysql'
    elif 'postgres' in engine:
        return 'postgres'
    elif 'sqlserver' in engine:
        return 'sqlserver'
    elif 'oracle' in engine:
        return 'oracle'
    elif 'db2' in engine:
        return 'db2'
    elif 'docdb' in engine:
        return 'docdb'
    else:
        raise ValueError(f"Unsupported engine: {engine}")

def get_scripts(engine_prefix):
    """Retrieve SQL scripts from S3 for the given engine"""
    scripts = []
    
    try:
        response = s3.list_objects_v2(
            Bucket=SCRIPTS_BUCKET,
            Prefix=f"{engine_prefix}/"
        )
        
        if 'Contents' not in response:
            return scripts
        
        for obj in sorted(response['Contents'], key=lambda x: x['Key']):
            key = obj['Key']
            
            # Skip directories
            if key.endswith('/'):
                continue
            
            # Get script content
            script_obj = s3.get_object(Bucket=SCRIPTS_BUCKET, Key=key)
            script_content = script_obj['Body'].read().decode('utf-8')
            
            script_name = key.split('/')[-1]
            scripts.append((script_name, script_content))
        
    except Exception as e:
        print(f"Error retrieving scripts for {engine_prefix}: {str(e)}")
    
    return scripts
