# RDS Forensic Analysis - Deployment Guide

## Quick Start

### 1. Prerequisites Check
```bash
# Verify AWS CLI
aws --version

# Verify Docker
docker --version

# Set your AWS account ID and region
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
export AWS_REGION=us-east-1
```

### 2. Create S3 Buckets
```bash
# Create buckets
aws s3 mb s3://my-forensic-scripts-${AWS_ACCOUNT_ID}
aws s3 mb s3://my-forensic-artifacts-${AWS_ACCOUNT_ID}

# Upload example scripts
cd rds-forensics
aws s3 sync example-scripts/ s3://my-forensic-scripts-${AWS_ACCOUNT_ID}/
```

### 3. Create Database Credentials Secret
```bash
# Create secret for database password
aws secretsmanager create-secret \
    --name rds-forensics-db-password \
    --description "Database password for RDS forensic analysis" \
    --secret-string '{"password":"YourSecurePassword123!"}'

# Get the ARN (save this for CloudFormation)
export SECRET_ARN=$(aws secretsmanager describe-secret \
    --secret-id rds-forensics-db-password \
    --query ARN --output text)
```

### 4. Build and Push Docker Image
```bash
cd lambda-container
./build-and-push.sh ${AWS_ACCOUNT_ID} ${AWS_REGION}

# Save the image URI
export IMAGE_URI="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/rds-forensics:latest"
```

### 5. Deploy CloudFormation Stack

**Option A: Without VPC (for public RDS instances)**
```bash
aws cloudformation deploy \
  --template-file cloudformation.yaml \
  --stack-name rds-forensics \
  --parameter-overrides \
      ScriptsBucket=my-forensic-scripts-${AWS_ACCOUNT_ID} \
      ArtifactsBucket=my-forensic-artifacts-${AWS_ACCOUNT_ID} \
      DatabaseUsername=forensic_user \
      DatabasePasswordSecretArn=${SECRET_ARN} \
      LambdaImageUri=${IMAGE_URI} \
  --capabilities CAPABILITY_NAMED_IAM \
  --region ${AWS_REGION}
```

**Option B: With VPC (for private RDS instances)**
```bash
# Get your VPC and subnet IDs
export VPC_ID=vpc-xxxxx
export SUBNET_IDS=subnet-xxxxx,subnet-yyyyy

aws cloudformation deploy \
  --template-file cloudformation.yaml \
  --stack-name rds-forensics \
  --parameter-overrides \
      ScriptsBucket=my-forensic-scripts-${AWS_ACCOUNT_ID} \
      ArtifactsBucket=my-forensic-artifacts-${AWS_ACCOUNT_ID} \
      DatabaseUsername=forensic_user \
      DatabasePasswordSecretArn=${SECRET_ARN} \
      LambdaImageUri=${IMAGE_URI} \
      VpcId=${VPC_ID} \
      SubnetIds=${SUBNET_IDS} \
  --capabilities CAPABILITY_NAMED_IAM \
  --region ${AWS_REGION}
```

### 6. Configure Database Access

For each RDS instance, create the forensic user:

**MySQL/Aurora MySQL:**
```sql
CREATE USER 'forensic_user'@'%' IDENTIFIED BY 'YourSecurePassword123!';
GRANT SELECT ON *.* TO 'forensic_user'@'%';
GRANT PROCESS ON *.* TO 'forensic_user'@'%';
FLUSH PRIVILEGES;
```

**PostgreSQL/Aurora PostgreSQL:**
```sql
CREATE USER forensic_user WITH PASSWORD 'YourSecurePassword123!';
GRANT pg_read_all_data TO forensic_user;
GRANT pg_monitor TO forensic_user;
```

**SQL Server:**
```sql
CREATE LOGIN forensic_user WITH PASSWORD = 'YourSecurePassword123!';
CREATE USER forensic_user FOR LOGIN forensic_user;
ALTER SERVER ROLE ##MS_ServerStateReader## ADD MEMBER forensic_user;
```

### 7. Update Security Groups

Add Lambda security group to RDS security group inbound rules:
```bash
# Get Lambda security group ID
export LAMBDA_SG=$(aws cloudformation describe-stacks \
    --stack-name rds-forensics \
    --query "Stacks[0].Outputs[?OutputKey=='LambdaSecurityGroup'].OutputValue" \
    --output text)

# Add rule to RDS security group (replace with your RDS SG)
aws ec2 authorize-security-group-ingress \
    --group-id sg-xxxxx \
    --protocol tcp \
    --port 3306 \
    --source-group ${LAMBDA_SG}
```

### 8. Test the System

**Test single instance:**
```bash
aws lambda invoke \
  --function-name rds-forensics-main \
  --payload '{"DBInstanceIdentifier": "my-test-db"}' \
  --cli-binary-format raw-in-base64-out \
  response.json

cat response.json
```

**Test full scan:**
```bash
aws lambda invoke \
  --function-name rds-forensics-main \
  --payload '{}' \
  --cli-binary-format raw-in-base64-out \
  response.json

cat response.json
```

### 9. Check Results

```bash
# List artifacts
aws s3 ls s3://my-forensic-artifacts-${AWS_ACCOUNT_ID}/ --recursive

# Download results for specific instance
aws s3 sync \
  s3://my-forensic-artifacts-${AWS_ACCOUNT_ID}/my-test-db/ \
  ./results/
```

### 10. Monitor Execution

```bash
# View main Lambda logs
aws logs tail /aws/lambda/rds-forensics-main --follow

# View worker Lambda logs
aws logs tail /aws/lambda/rds-forensics-worker --follow

# Check SQS queue
aws sqs get-queue-attributes \
  --queue-url $(aws cloudformation describe-stacks \
      --stack-name rds-forensics \
      --query "Stacks[0].Outputs[?OutputKey=='QueueUrl'].OutputValue" \
      --output text) \
  --attribute-names ApproximateNumberOfMessages
```

## Troubleshooting

### Lambda Timeout
- Increase timeout in CloudFormation (max 15 minutes)
- Reduce number of scripts or optimize queries

### Connection Refused
- Verify Lambda is in correct VPC/subnets
- Check security group rules
- Verify RDS instance is available

### Authentication Failed
- Verify Secrets Manager secret format
- Check database user exists and has permissions
- Test credentials manually

### No Scripts Found
- Verify S3 bucket name and prefix
- Check IAM permissions for S3 access
- Ensure scripts are uploaded correctly

## Cleanup

```bash
# Delete CloudFormation stack
aws cloudformation delete-stack --stack-name rds-forensics

# Delete S3 buckets (after emptying)
aws s3 rm s3://my-forensic-scripts-${AWS_ACCOUNT_ID} --recursive
aws s3 rb s3://my-forensic-scripts-${AWS_ACCOUNT_ID}

aws s3 rm s3://my-forensic-artifacts-${AWS_ACCOUNT_ID} --recursive
aws s3 rb s3://my-forensic-artifacts-${AWS_ACCOUNT_ID}

# Delete ECR repository
aws ecr delete-repository --repository-name rds-forensics --force

# Delete secret
aws secretsmanager delete-secret \
    --secret-id rds-forensics-db-password \
    --force-delete-without-recovery
```
