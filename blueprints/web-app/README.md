# web-app

An internal web app, reachable only from the group's networks, on top of the [shared base](../base/README.md). The account-level part comes from the base; only the workload part is here. Nothing here faces the internet; that needs the platform edge and a decision of its own.

| Cloud | Workload part adds |
| --- | --- |
| AWS | An ECR repository named after the app (immutable tags, scan on push, the account's KMS key, last 50 images kept) and an ECS cluster per region with enhanced Container Insights. The team adds services, task definitions and an internal load balancer inside its VPC. App roles may use ECS, ECR, load balancing, auto scaling, Cloud Map, Lambda, API Gateway, DynamoDB, S3, SQS, SNS, EventBridge and Step Functions |
| Azure | A Linux App Service on Premium v3: HTTPS only, TLS 1.2, no FTP or basic publishing, public access off, a private endpoint for inbound, VNet integration on its own delegated subnet with all outbound traffic through the VNet, and a health check. Critical and important apps run three workers across zones. The deploy identity gets Website Contributor on the app only |
| GCP | A Cloud Run service that takes traffic only from an internal load balancer, runs as its own service account, uses an HSM key, and sends all outbound traffic through the Shared VPC when the project has a subnet. An Artifact Registry repository in Sydney with immutable tags on the same key. The deploy service account may act as the runtime identity |

## Optional parts

Off by default, and AWS only so far. The request's `webApp` block switches them on.

| Part | Request | What it adds |
| --- | --- | --- |
| AI | `ai: true` | App roles may call approved Claude models through Bedrock in Sydney and Melbourne. Every call is logged to the log archive, and model profiles must carry the account's cost tags ([aws/0031](../../docs/decisions/aws/0031-web-app-ai.md)) |
| PostgreSQL | `database: postgres` | An RDS for PostgreSQL instance in the app's private subnets: encrypted, TLS only, admin login in Secrets Manager, two zones in prod ([aws/0032](../../docs/decisions/aws/0032-web-app-database.md)) |

An app that signs staff in with Microsoft or reads GitHub also asks for `network: { internet: approved, destinations: [...] }` ([aws/0033](../../docs/decisions/aws/0033-approved-egress.md)).

The team repo gets the names it deploys to as Actions variables (`ECR_REPOSITORY`, `ECS_CLUSTER`, and with a database `DATABASE_HOST`, `DATABASE_NAME`, `DATABASE_SECRET_ARN`, `DATABASE_CLIENT_SG_ID`; `WEB_APP_NAME`, `WEB_RESOURCE_GROUP`; `IMAGE_REGISTRY`, `CLOUD_RUN_SERVICE`, `RUNTIME_SA`).
