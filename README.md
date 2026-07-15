# RDS Forensic Artifacts

Automated forensic analysis system for AWS RDS/Aurora database instances. Discovers instances, executes engine-specific diagnostic scripts, and stores structured results in S3.

## Components

| Directory | Description |
|-----------|-------------|
| [lambda-container/](lambda-container/) | Lambda container image — orchestrator and worker functions |
| [example-scripts/](example-scripts/) | Engine-specific SQL/JS diagnostic scripts for MySQL, PostgreSQL, SQL Server, Oracle, DB2, and DocumentDB |
| [cloudformation.yaml](cloudformation.yaml) | Infrastructure as Code for the full stack |

## Documentation

- [Full Architecture & Usage](docs/architecture.md) — system design, supported engines, output format, troubleshooting
- [Deployment Guide](DEPLOYMENT.md) — step-by-step deployment instructions
- [EventBridge Migration](eventbridge-migration.md) — migrating from per-instance to consolidated scheduling
- [Project Summary](PROJECT_SUMMARY.md) — feature overview and quick start

## Architecture

```
EventBridge/API → Main Lambda (Orchestrator)
                      │
                      ├── ≤5 instances → process directly
                      │
                      └── >5 instances → SQS → Worker Lambdas
                                                    │
                                                    ▼
                                              S3 Artifacts
                                         /{db-id}/{timestamp}/
```

## Supported Engines

- MySQL / Aurora MySQL
- PostgreSQL / Aurora PostgreSQL
- SQL Server
- Oracle
- IBM DB2
- DocumentDB (MongoDB compatible)

## Quick Start

```bash
# Build and push Lambda container
cd lambda-container
./build-and-push.sh <account-id> <region>

# Deploy infrastructure
aws cloudformation deploy \
  --template-file cloudformation.yaml \
  --stack-name rds-forensics \
  --parameter-overrides \
      ScriptsBucket=your-scripts-bucket \
      ArtifactsBucket=your-artifacts-bucket \
      DatabasePasswordSecretArn=arn:aws:secretsmanager:... \
  --capabilities CAPABILITY_NAMED_IAM

# Run a scan
aws lambda invoke --function-name rds-forensics-main --payload '{}' response.json
```

## License

This project is licensed under the Apache-2.0 license License. See [LICENSE](LICENSE).

Third-party dependency licenses are documented in `Notice.txt` files in this repository.
