# RDS Forensic Analysis System

## Overview

Automated forensic analysis system for RDS/Aurora database instances that:
- Discovers all RDS instances in an account
- Distributes workload across multiple Lambda workers when >5 instances detected
- Executes engine-specific SQL scripts from S3
- Stores results in S3 with timestamp organization

## Architecture

```
┌─────────────┐
│ EventBridge │ (scheduled or manual trigger)
│   or API    │
└──────┬──────┘
       │
       ▼
┌─────────────────┐
│  Main Lambda    │ (Orchestrator)
│  - List RDS     │
│  - Fan-out >5   │
└────┬────────────┘
     │
     ├─── <5 instances: Process directly
     │
     └─── >5 instances ──▶ ┌─────────┐
                           │   SQS   │
                           └────┬────┘
                                │
                         ┌──────┴──────┐
                         ▼              ▼
                    ┌─────────┐   ┌─────────┐
                    │ Worker  │   │ Worker  │
                    │ Lambda  │   │ Lambda  │
                    └────┬────┘   └────┬────┘
                         │              │
                         ▼              ▼
                    ┌──────────────────────┐
                    │   S3 Artifacts       │
                    │   /dbid/timestamp/   │
                    └──────────────────────┘
```

## Supported Database Engines

- MySQL / Aurora MySQL
- PostgreSQL / Aurora PostgreSQL
- SQL Server
- Oracle
- IBM DB2
- DocumentDB (MongoDB compatible)

## Deployment

### Prerequisites

- AWS CLI configured
- Docker installed (for building Lambda container)
- Appropriate IAM permissions

### Steps

1. **Create S3 buckets**:
```bash
aws s3 mb s3://your-forensic-scripts-bucket
aws s3 mb s3://your-forensic-artifacts-bucket
```

2. **Upload SQL scripts** to the scripts bucket:
```
s3://your-forensic-scripts-bucket/
├── mysql/
│   ├── 01-users.sql
│   └── 02-connections.sql
├── postgres/
│   ├── 01-roles.sql
│   └── 02-activity.sql
├── sqlserver/
├── oracle/
├── db2/
└── docdb/
```

3. **Update parameters** in `cloudformation.yaml`:
   - `ScriptsBucket`
   - `ArtifactsBucket`
   - `DatabaseUsername`
   - `DatabasePasswordSecretArn`

4. **Build and push Docker image**:
```bash
cd lambda-container
./build-and-push.sh <your-account-id> <region>
```

5. **Deploy CloudFormation stack**:
```bash
aws cloudformation deploy \
  --template-file cloudformation.yaml \
  --stack-name rds-forensics \
  --parameter-overrides \
      ScriptsBucket=your-forensic-scripts-bucket \
      ArtifactsBucket=your-forensic-artifacts-bucket \
      DatabaseUsername=forensic_user \
      DatabasePasswordSecretArn=arn:aws:secretsmanager:region:account:secret:db-password \
  --capabilities CAPABILITY_IAM
```

## Usage

### Scan All Instances

Invoke the main Lambda without parameters:
```bash
aws lambda invoke \
  --function-name rds-forensics-main \
  --payload '{}' \
  response.json
```

### Scan Specific Instance

```bash
aws lambda invoke \
  --function-name rds-forensics-main \
  --payload '{"DBInstanceIdentifier": "my-database"}' \
  response.json
```

### EventBridge Scheduled Scan

The CloudFormation template includes an optional EventBridge rule (disabled by default).
Enable it to run daily scans:
```bash
aws events enable-rule --name rds-forensics-daily-scan
```

## Output Structure

Artifacts are stored in S3:
```
s3://artifacts-bucket/
└── my-database-instance/
    └── 2026-02-06_18-30-45/
        ├── 01-users.sql.json
        ├── 02-connections.sql.json
        └── metadata.json
```

Each result file contains:
```json
{
  "script": "01-users.sql",
  "execution_time": "2026-02-06T18:30:45Z",
  "duration_seconds": 1.23,
  "rows_returned": 42,
  "columns": ["username", "created_at"],
  "data": [...]
}
```

## Security Considerations

1. **Database Credentials**: Stored in AWS Secrets Manager
2. **Network Access**: Lambda must have network access to RDS instances (VPC configuration)
3. **IAM Permissions**: Least privilege access to RDS, S3, SQS, Secrets Manager
4. **Encryption**: All S3 artifacts encrypted at rest (SSE-S3)

## Monitoring

CloudWatch Logs:
- `/aws/lambda/rds-forensics-main`
- `/aws/lambda/rds-forensics-worker`

Key metrics:
- Lambda invocations
- Lambda errors
- SQS queue depth
- Lambda duration

## Troubleshooting

### Connection Timeouts
- Verify Lambda is in same VPC as RDS
- Check security group rules
- Verify RDS instance is available

### Authentication Failures
- Verify Secrets Manager secret format
- Check database user permissions
- Ensure user exists on target database

### Script Execution Errors
- Check SQL syntax for specific engine
- Verify user has required permissions
- Review CloudWatch logs for detailed errors

## Cost Estimation

For 100 RDS instances scanned daily:
- Lambda: ~$5/month (assuming 2min per instance)
- S3: ~$1/month (assuming 10MB per scan)
- SQS: <$1/month
- **Total: ~$7/month**

## Limitations

- Lambda timeout: 15 minutes max per instance
- Concurrent Lambda executions: Account limit (default 1000)
- SQS batch size: 10 messages
- Container image size: 10GB max
