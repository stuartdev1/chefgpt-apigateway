# chefGPT API Gateway

Terraform repository for provisioning an HTTP API Gateway that exposes a BFF (Backend for Frontend) Lambda function for the chefGPT application.

## Architecture

This infrastructure includes:

- **HTTP API Gateway** - Routes all requests (`/*`) to the Lambda function
- **Lambda Function** - BFF function with configurable runtime, handler, and resources
- **IAM Roles** - Execution role for Lambda with CloudWatch Logs permissions
- **CloudWatch Logs** - Log groups for both Lambda and API Gateway
- **S3 Backend** - Remote state storage using the same bucket as `chefgpt-aws-config`

## Project Structure

```
chefgpt-apigateway/
├── .github/
│   └── workflows/
│       ├── terraform-plan.yml    # Plan on PRs
│       └── terraform-deploy.yml  # Deploy on main
├── main.tf                       # Main Terraform configuration
├── variables.tf                  # Variable definitions
├── outputs.tf                   # Output values (API Gateway URL, etc.)
├── terraform.tfvars             # Variable values
├── .gitignore                   # Terraform ignore patterns
└── README.md                    # This file
```

## Prerequisites

1. **AWS Account**: You need an AWS account with appropriate permissions
2. **AWS CLI**: Install and configure AWS CLI
   ```bash
   aws configure
   ```
3. **Terraform**: Install Terraform (>= 1.0)
   ```bash
   brew install terraform  # macOS
   # or download from https://www.terraform.io/downloads
   ```
4. **S3 Backend**: The S3 bucket `chefgpt-terraform-state-766542705798` must exist (from `chefgpt-aws-config`)

## Configuration

### Variables

The configuration uses variables defined in `terraform.tfvars`. Key variables include:

- `aws_region` - AWS region (default: `us-east-1`)
- `project_name` - Project name (default: `chefGPT`)
- `lambda_function_name` - Lambda function name (default: `chefgpt-bff`)
- `lambda_runtime` - Lambda runtime (default: `python3.11`)
- `lambda_handler` - Lambda handler function (default: `lambda_function.lambda_handler`)
- `lambda_timeout` - Lambda timeout in seconds (default: `30`)
- `lambda_memory_size` - Lambda memory in MB (default: `256`)
- `api_gateway_stage_name` - API Gateway stage name (default: `$default`)

### Lambda Function

**Note**: The Lambda function expects a deployment package at `lambda_function.zip`. You need to create this file before running `terraform apply`. The function code should be deployed separately.

Example for Python:
```bash
zip lambda_function.zip lambda_function.py
```

## Setup Instructions

### Local Setup

1. **Review configuration**

   Edit `terraform.tfvars` if needed to match your requirements.

2. **Initialize Terraform**

   ```bash
   terraform init
   ```

3. **Review the execution plan**

   ```bash
   terraform plan
   ```

4. **Apply the configuration**

   ```bash
   terraform apply
   ```

   Type `yes` when prompted to confirm.

5. **View outputs**

   ```bash
   terraform output
   ```

   This will show the API Gateway URL and other important values.

### Lambda Deployment Package

Before applying Terraform, you need to create a Lambda deployment package:

**For Python:**
```bash
# Create a simple handler (example)
cat > lambda_function.py << EOF
def lambda_handler(event, context):
    return {
        'statusCode': 200,
        'body': 'Hello from chefGPT BFF!'
    }
EOF

# Create deployment package
zip lambda_function.zip lambda_function.py
```

**For Node.js:**
```bash
# Create a simple handler (example)
cat > index.js << EOF
exports.handler = async (event) => {
    return {
        statusCode: 200,
        body: JSON.stringify('Hello from chefGPT BFF!')
    };
};
EOF

# Create deployment package
zip lambda_function.zip index.js
```

**Note**: The `lambda_function.zip` file is gitignored and should not be committed. You'll need to create it locally or as part of your CI/CD pipeline.

## GitHub Actions CI/CD

This project includes GitHub Actions workflows for automated Terraform deployments.

### Workflows

1. **`terraform-plan.yml`** - Runs plan on pull requests
   - Triggers on PRs that modify Terraform files
   - Runs `terraform fmt -check`
   - Runs `terraform validate`
   - Runs `terraform plan`
   - Comments plan output on PR

2. **`terraform-deploy.yml`** - Deploys on main branch
   - Triggers on push to `main` branch
   - Runs format check and validation
   - Runs `terraform plan`
   - Runs `terraform apply` (auto-approve)

### Setup Instructions

#### 1. Create IAM Role for GitHub Actions

You need to create an IAM role in AWS that GitHub Actions can assume using OIDC (OpenID Connect).

**Option A: Use the helper script from chefgpt-aws-config**

```bash
cd /Users/stuartgeller/Development/chefgpt-aws-config/scripts
./setup-github-actions-iam.sh <AWS_ACCOUNT_ID> <GITHUB_ORG> <REPO_NAME>
# Example: ./setup-github-actions-iam.sh 766542705798 myorg chefgpt-apigateway
```

**Option B: Manual setup**

Create the IAM role:

```bash
aws iam create-role \
  --role-name GitHubActions-Terraform-APIGateway \
  --assume-role-policy-document '{
    "Version": "2012-10-17",
    "Statement": [{
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::YOUR_ACCOUNT_ID:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRole",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:YOUR_GITHUB_ORG/chefgpt-apigateway:*"
        }
      }
    }]
  }'
```

Attach policy:

```bash
aws iam attach-role-policy \
  --role-name GitHubActions-Terraform-APIGateway \
  --policy-arn arn:aws:iam::aws:policy/AdministratorAccess
```

Get the role ARN:

```bash
aws iam get-role --role-name GitHubActions-Terraform-APIGateway --query 'Role.Arn' --output text
```

#### 2. Configure GitHub OIDC Provider (if not already done)

If you haven't set up OIDC provider in AWS (from chefgpt-aws-config):

```bash
aws iam create-open-id-connect-provider \
  --url https://token.actions.githubusercontent.com \
  --client-id-list sts.amazonaws.com \
  --thumbprint-list 6938fd4d98bab03faadb97b34396831e3780aea1
```

#### 3. Configure GitHub Secrets

Add the IAM role ARN as a GitHub secret:

1. Go to your GitHub repository
2. Navigate to **Settings** → **Secrets and variables** → **Actions**
3. Add the following secret:
   - `AWS_ROLE_ARN`: The ARN of the IAM role (e.g., `arn:aws:iam::766542705798:role/GitHubActions-Terraform-APIGateway`)

### Usage

#### Automatic Deployment

1. Push changes to `main` branch
2. GitHub Actions will automatically:
   - Format check
   - Validate
   - Plan
   - Apply (if successful)

#### Pull Request Plans

When you open a PR that changes Terraform files:

- The workflow automatically runs `terraform plan`
- Plan output is posted as a comment on the PR
- No changes are applied automatically

## Outputs

After applying, Terraform will output:

- `api_gateway_url` - The API Gateway invoke URL (use this to call your API)
- `api_gateway_id` - API Gateway ID
- `lambda_function_arn` - Lambda function ARN
- `lambda_function_name` - Lambda function name
- `lambda_function_invoke_arn` - Lambda function invoke ARN

## API Gateway Configuration

The API Gateway is configured with:

- **Protocol**: HTTP API (cheaper and simpler than REST API)
- **Routes**: Default route (`$default`) that proxies all requests to Lambda
- **CORS**: Enabled for all origins, methods, and headers
- **Stage**: `$default` with auto-deploy enabled
- **Access Logging**: Enabled to CloudWatch Logs

## Updating Lambda Function Code

To update the Lambda function code:

1. Update your Lambda function code
2. Create a new deployment package:
   ```bash
   zip lambda_function.zip lambda_function.py
   ```
3. Run `terraform apply` - Terraform will detect the change in `source_code_hash` and update the function

Alternatively, you can use AWS CLI or other deployment tools to update the Lambda function code without changing Terraform.

## Destroying Infrastructure

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete the API Gateway, Lambda function, and all associated resources. Be careful!

## Remote State

The Terraform state is stored remotely in S3:

- **Bucket**: `chefgpt-terraform-state-766542705798`
- **Key**: `apigateway/terraform.tfstate`
- **Region**: `us-east-1`

This ensures:
- State files are stored securely
- Team members can collaborate
- State is versioned and backed up

## Security Notes

- The Lambda execution role has minimal required permissions (CloudWatch Logs)
- API Gateway uses HTTP API with CORS enabled (adjust CORS settings in `main.tf` if needed)
- All resources are tagged with project and environment information
- Consider adding additional security measures based on your compliance requirements

## Troubleshooting

**Terraform fails with "Error loading state":**
- Ensure the S3 bucket `chefgpt-terraform-state-766542705798` exists
- Check your AWS credentials have access to the bucket

**Lambda function not found:**
- Ensure `lambda_function.zip` exists in the project root
- Check that the handler path matches your deployment package structure

**API Gateway returns 500:**
- Check CloudWatch Logs for Lambda function errors
- Verify Lambda function has proper error handling
- Check API Gateway logs in CloudWatch

**GitHub Actions fails with "AssumeRole" error:**
- Verify the IAM role ARN in GitHub secrets is correct
- Check that the OIDC provider is configured correctly
- Ensure the role trust policy allows your GitHub repository

## Best Practices

1. **Always review `terraform plan` before applying**
2. **Test changes locally before pushing to main**
3. **Use PRs to review infrastructure changes**
4. **Keep `lambda_function.zip` out of version control** (already in `.gitignore`)
5. **Monitor CloudWatch Logs for Lambda and API Gateway**
6. **Use version tags for production deployments** (if you add environment support later)

## Support

For issues or questions, please refer to:

- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS API Gateway v2](https://docs.aws.amazon.com/apigateway/latest/developerguide/http-api.html)
- [AWS Lambda](https://docs.aws.amazon.com/lambda/)
