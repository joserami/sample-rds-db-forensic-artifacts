# EventBridge Rules Migration

## Current Setup (Temporary)

Three EventBridge rules running every 2 minutes for specific database instances:
- `rds-forensics-mysql-1-every-2min` → forensics-mysql-1
- `rds-forensics-mssql-1-every-2min` → forensics-mssql-1
- `rds-forensics-pg-1-every-2min` → forensics-pg-1

## Migration Steps

### Step 1: Remove Temporary Rules

```bash
# Remove targets from rules
aws events remove-targets \
  --rule rds-forensics-mysql-1-every-2min \
  --ids 1 \
  --region us-east-1

aws events remove-targets \
  --rule rds-forensics-mssql-1-every-2min \
  --ids 1 \
  --region us-east-1

aws events remove-targets \
  --rule rds-forensics-pg-1-every-2min \
  --ids 1 \
  --region us-east-1

# Delete the rules
aws events delete-rule \
  --name rds-forensics-mysql-1-every-2min \
  --region us-east-1

aws events delete-rule \
  --name rds-forensics-mssql-1-every-2min \
  --region us-east-1

aws events delete-rule \
  --name rds-forensics-pg-1-every-2min \
  --region us-east-1

# Remove Lambda permissions
aws lambda remove-permission \
  --function-name rds-forensics-main \
  --statement-id EventBridge-rds-forensics-mysql-1 \
  --region us-east-1

aws lambda remove-permission \
  --function-name rds-forensics-main \
  --statement-id EventBridge-rds-forensics-mssql-1 \
  --region us-east-1

aws lambda remove-permission \
  --function-name rds-forensics-main \
  --statement-id EventBridge-rds-forensics-pg-1 \
  --region us-east-1
```

### Step 2: Create Single Rule for All Instances

```bash
# Create the rule
aws events put-rule \
  --name rds-forensics-all-instances-every-2min \
  --description "Trigger forensics scan for all RDS instances every 2 minutes" \
  --schedule-expression "rate(2 minutes)" \
  --state ENABLED \
  --region us-east-1

# Add Lambda target (no payload = scan all instances)
aws events put-targets \
  --rule rds-forensics-all-instances-every-2min \
  --targets "Arn=arn:aws:lambda:us-east-1:476969822425:function:rds-forensics-main,Id=1" \
  --region us-east-1

# Grant EventBridge permission to invoke Lambda
aws lambda add-permission \
  --function-name rds-forensics-main \
  --statement-id EventBridge-rds-forensics-all-instances \
  --action lambda:InvokeFunction \
  --principal events.amazonaws.com \
  --source-arn arn:aws:events:us-east-1:476969822425:rule/rds-forensics-all-instances-every-2min \
  --region us-east-1
```

## Verification

```bash
# List all EventBridge rules
aws events list-rules --region us-east-1 | grep rds-forensics

# Check Lambda permissions
aws lambda get-policy --function-name rds-forensics-main --region us-east-1
```

## Notes

- The single rule without payload will trigger the Lambda to discover and scan all RDS instances
- If >5 instances are detected, the Lambda will automatically fan out to SQS workers
- Ensure all instances have the forensic user created before migration
