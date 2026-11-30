# Credit Ledger API on AWS (Terraform)

A small serverless API that records credit given to customers and payments received, and returns each customer's balance. The whole setup is created with Terraform.

## Architecture

Client -> API Gateway -> Lambda (Python) -> DynamoDB

## What Terraform creates

- **DynamoDB table** to store ledger entries
- **Lambda function** (Python) that adds entries and calculates balances
- **IAM role and policy** so the Lambda can only access its own table and write logs
- **API Gateway (HTTP API)** with routes that call the Lambda
- **S3 bucket** (versioned, encrypted, not public) that stores the Terraform state remotely

## Terraform concepts used

- Variables and outputs
- References between resources
- Remote state in S3 with locking
- Least-privilege IAM

## API

| Method | Path | Body |
|---|---|---|
| POST | `/customers/{customer_id}/entries` | `{"type": "credit" or "debit", "amount": 500, "note": "optional"}` |
| GET | `/customers/{customer_id}/entries` | none, returns entries and balance |

## How to run

1. Install Terraform and the AWS CLI, and run `aws configure`
2. Create the state bucket (`s3.tf`) first, then set its name in the `backend` block in `version.tf`
3. Run:

```bash
terraform init
terraform plan
terraform apply
```

4. Try the API:

```bash
API=$(terraform output -raw api_url)

curl -X POST "$API/customers/ramesh/entries" \
  -H "content-type: application/json" \
  -d '{"type":"credit","amount":500,"note":"groceries"}'

curl "$API/customers/ramesh/entries"
```

## Architecture

```mermaid
flowchart LR
    U[Client / curl] -->|HTTPS request| A[API Gateway<br/>HTTP API]
    A -->|triggers| L[Lambda<br/>Python]
    L -->|PutItem / Query| D[(DynamoDB<br/>entries table)]
    L -.->|logs| C[CloudWatch Logs]
    R[IAM role<br/>least privilege] -.->|allows only this table| L
```

## How Terraform manages it

```mermaid
flowchart TD
    F[Terraform files<br/>main.tf, lambda.tf, apigateway.tf, s3.tf] -->|terraform plan / apply| T[Terraform]
    T -->|creates and updates| AWS[AWS resources<br/>DynamoDB, Lambda, IAM, API Gateway, S3]
    T <-->|reads and writes state, with locking| S[(S3 bucket<br/>terraform.tfstate)]
```

## Notes

- Region: ap-southeast-2 (Sydney)
- The state bucket stores Terraform's own state, so do not run `terraform destroy` on the whole project without removing the bucket from the state first.

## CI

GitHub Actions runs `terraform fmt -check` and `terraform validate` on every push and pull request.
