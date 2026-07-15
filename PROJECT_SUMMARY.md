# RDS Forensic Analysis System

Complete serverless solution for automated forensic analysis of RDS/Aurora database instances.

## Features

✅ Multi-engine support (MySQL, PostgreSQL, SQL Server, Oracle, DB2, DocumentDB)  
✅ Automatic instance discovery  
✅ Parallel processing for large fleets (>5 instances)  
✅ Configurable SQL scripts per engine  
✅ Timestamped artifact storage in S3  
✅ VPC support for private databases  
✅ Secrets Manager integration  
✅ CloudWatch logging and monitoring  

## Quick Links

- [📖 Full Documentation](README.md)
- [🚀 Deployment Guide](DEPLOYMENT.md)
- [📁 Project Structure](#project-structure)

## Architecture

```
EventBridge → Main Lambda → [>5 instances?] → SQS → Worker Lambdas → S3
                    ↓                                      ↓
                [≤5 instances]                      RDS Instances
                    ↓
              Worker Lambdas
```

## Project Structure

```
rds-forensics/
├── README.md                    # Full documentation
├── DEPLOYMENT.md                # Step-by-step deployment guide
├── cloudformation.yaml          # Infrastructure as Code
├── lambda-container/
│   ├── Dockerfile              # Lambda container definition
│   ├── requirements.txt        # Python dependencies
│   ├── build-and-push.sh       # Build script
│   ├── main.py                 # Orchestrator Lambda
│   ├── worker.py               # Worker Lambda
│   └── db_connector.py         # Database connection logic
└── example-scripts/            # Sample SQL scripts
    ├── mysql/
    ├── postgres/
    ├── sqlserver/
    ├── oracle/
    ├── db2/
    └── docdb/
```

## Quick Start

```bash
# 1. Build and push container
cd lambda-container
./build-and-push.sh <account-id> <region>

# 2. Deploy stack
aws cloudformation deploy \
  --template-file cloudformation.yaml \
  --stack-name rds-forensics \
  --parameter-overrides \
      ScriptsBucket=my-scripts-bucket \
      ArtifactsBucket=my-artifacts-bucket \
      DatabasePasswordSecretArn=arn:aws:secretsmanager:... \
      LambdaImageUri=<account-id>.dkr.ecr.<region>.amazonaws.com/rds-forensics:latest \
  --capabilities CAPABILITY_NAMED_IAM

# 3. Run forensic scan
aws lambda invoke \
  --function-name rds-forensics-main \
  --payload '{}' \
  response.json
```

## Usage Examples

**Scan all instances:**
```bash
aws lambda invoke --function-name rds-forensics-main --payload '{}' response.json
```

**Scan specific instance:**
```bash
aws lambda invoke --function-name rds-forensics-main \
  --payload '{"DBInstanceIdentifier": "my-database"}' response.json
```

**Schedule daily scans:**
```bash
aws events enable-rule --name rds-forensics-daily-scan
```

## Output Format

Results stored in S3:
```
s3://artifacts-bucket/
└── database-instance-id/
    └── 2026-02-06_18-30-45/
        ├── 01-users.sql.json
        ├── 02-connections.sql.json
        └── metadata.json
```

## Requirements

- AWS CLI configured
- Docker installed
- IAM permissions for Lambda, RDS, S3, SQS, Secrets Manager
- Database credentials in Secrets Manager

## Security

- Database credentials stored in AWS Secrets Manager
- VPC support for private RDS instances
- Least privilege IAM roles
- S3 encryption at rest
- CloudWatch logging enabled

## Cost Estimate

For 100 RDS instances scanned daily:
- Lambda: ~$5/month
- S3: ~$1/month
- SQS: <$1/month
- **Total: ~$7/month**

## Support

For issues or questions, review:
1. [Deployment Guide](DEPLOYMENT.md) - Step-by-step instructions
2. [Full Documentation](README.md) - Architecture and troubleshooting
3. CloudWatch Logs - `/aws/lambda/rds-forensics-*`

## License

This is example code for educational purposes. Review and test thoroughly before production use.
