# Terraform Platform CI/CD Project

A modular Terraform Infrastructure as Code (IaC) project targeting the local **AWS Emulator** (`https://127.0.0.1:9297`) with S3 remote state locking (`use_lockfile = true`) and a GitHub Actions CI/CD pipeline featuring automated validation, pull request plan previews, and protected manual-approval deployments.

---

## 1. Architecture

```mermaid
flowchart LR
    Dev["Developer / PR"] --> GHA["GitHub Actions CI/CD"]
    GHA -->|"1. fmt, init, validate, plan"| PR["Pull Request Plan Comment"]
    GHA -->|"2. Merge to main -> Wait for Reviewer"| Env["GitHub Environment: production"]
    Env -->|"3. Human Approval"| Apply["terraform apply & verify"]

    subgraph Emulator["AWS Emulator (https://127.0.0.1:9297)"]
        State["S3 Remote Backend\ns3://terraform-platform-state/platform/terraform.tfstate\n(use_lockfile = true)"]
        subgraph Net["modules/network"]
            VPC["VPC (10.20.0.0/16)"]
            IGW["Internet Gateway"]
            RT["Public Route Table"]
            Sub["Public Subnet (10.20.1.0/24)"]
            SG["Web Security Group (TCP 22, 80)"]
        end
        subgraph Comp["modules/compute"]
            EC2["EC2 Instance (t3.micro)"]
        end
        subgraph Stor["modules/storage"]
            S3["S3 Artifacts Bucket + Versioning"]
        end
    end

    Apply --> Net
    Apply --> Comp
    Apply --> Stor
    Apply -.-> State
```

### Module & File Layout

```text
terraform-platform-project/
├── .github/
│   └── workflows/
│       └── terraform.yml        # CI/CD pipeline (fmt, validate, plan, protected apply, manual destroy)
├── modules/
│   ├── network/                 # VPC, Internet Gateway, Public Subnet, Route Table, Security Group
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── compute/                 # EC2 application instance attached to network subnet & SG
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── storage/                 # S3 bucket with configurable versioning & force_destroy
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── main.tf                      # Root provider, S3 backend, locals, and module composition
├── variables.tf                 # Root input variable declarations
├── outputs.tf                   # Root outputs exported from child modules
├── terraform.tfvars             # Environment-specific configuration values
├── .terraform.lock.hcl          # Provider version lock file
├── .gitignore                   # Excludes .terraform/, *.tfstate*, *.tfplan, logs
└── README.md
```

### State Management

- **Backend:** `s3` pointing to `https://127.0.0.1:9297` (`bucket = "terraform-platform-state"`, `key = "platform/terraform.tfstate"`), outside the working directory.
- **Locking:** Native S3 lockfile enabled via `use_lockfile = true` (Terraform `>= 1.10.0`).
- **Git hygiene:** `.gitignore` ignores `*.tfstate`, `*.tfstate.*`, `.terraform/`, and plan files so no state is ever committed (`git ls-files | grep tfstate` returns empty).

---

## 2. How to Run Locally

### Prerequisites

- Terraform `>= 1.10.0`
- AWS CLI v2
- `aws-emulator` installed on Ubuntu/WSL (`aws-emulator_amd64.deb`)

### Step 1: Start the AWS Emulator

In a dedicated terminal:

```bash
aws-emulator --telemetry off
```

Wait until the emulator prints `endpoint_url: https://127.0.0.1:9297` and verify health:

```bash
curl -fsS --cacert ~/.aws/emulator/9297/ca.pem https://127.0.0.1:9297/__admin/health
```

### Step 2: Export Emulator Environment Variables

```bash
export AWS_ENDPOINT_URL=https://127.0.0.1:9297
export AWS_SHARED_CREDENTIALS_FILE="$HOME/.aws/emulator/9297/emulator_credentials"
export AWS_CONFIG_FILE="$HOME/.aws/emulator/9297/config"
export AWS_CA_BUNDLE="$HOME/.aws/emulator/9297/ca.pem"
export AWS_EC2_METADATA_DISABLED=true
export AWS_DISABLE_HOST_PREFIX_INJECTION=true
export AWS_REGION=us-east-1
export AWS_DEFAULT_REGION=us-east-1
unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_PROFILE
```

Verify caller identity returns Account `000000000000`:

```bash
aws sts get-caller-identity
```

### Step 3: Create the Remote State Bucket & Run Terraform

```bash
aws s3 mb s3://terraform-platform-state

terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
terraform apply
```

> **Note on Emulator In-Memory State:** Because `aws-emulator` keeps resources in memory, restarting the emulator clears both provisioned resources and the S3 state bucket. Re-create `s3://terraform-platform-state` after an emulator restart.

---

## 3. CI/CD & Approval Flow

The workflow in [`.github/workflows/terraform.yml`](.github/workflows/terraform.yml) runs on `pull_request` (targeting `main`), `push` (to `main`), and manual `workflow_dispatch`:

1. **`plan` job (`Format, Validate, and Plan`)**:
   - Checks out the repository and sets up Terraform (`1.15.8`, `terraform_wrapper: false`).
   - Runs `terraform fmt -check -recursive -diff` first — formatting errors fail immediately before any plan runs.
   - Installs and starts `aws-emulator` inside the `ubuntu-latest` runner, verifies `aws sts get-caller-identity` (`000000000000`), and creates `s3://terraform-platform-state`.
   - Runs `terraform init`, `terraform validate`, and `terraform plan -no-color -input=false | tee plan.txt`.
   - Uploads `plan.txt` as a workflow artifact and posts the formatted plan as a comment on pull requests.
2. **`apply` job (`Apply Infrastructure (Protected)`)**:
   - Runs **only** on `push` to `main` (or manual `workflow_dispatch` with `action=apply`), never on pull requests.
   - Bound to the **`production`** GitHub Environment with **Required reviewers** configured in repository settings.
   - Merging or pushing pauses the run at **Waiting for review** until a human reviewer clicks **Approve and deploy** in the GitHub UI.
   - Once approved, it provisions all 9 resources, runs `terraform output` and AWS CLI verification checks, executes two consecutive `terraform plan -detailed-exitcode` runs (verifying zero drift and clean state locking), and uploads `apply-verification.txt`.

---

## 4. Verification

After `terraform apply`, verify the provisioned resources against `terraform output` and confirm an empty follow-up plan:

```bash
# 1. Inspect Terraform outputs
terraform output

# 2. Verify resources on the AWS Emulator via AWS CLI
aws ec2 describe-vpcs --filters "Name=tag:Project,Values=platform-iac"
aws ec2 describe-subnets --filters "Name=tag:Project,Values=platform-iac"
aws ec2 describe-security-groups --filters "Name=tag:Project,Values=platform-iac"
aws ec2 describe-instances --filters "Name=tag:Project,Values=platform-iac"
aws s3 ls
aws s3 ls s3://terraform-platform-state/platform/

# 3. Verify idempotency & state locking (both must report No changes, exit code 0)
terraform plan -detailed-exitcode
terraform plan -detailed-exitcode

# 4. Verify no state files are tracked in Git
git ls-files | grep tfstate
```

---

## 5. Cleanup

### Local Cleanup

```bash
terraform destroy
```

Confirm all project resources are removed and a subsequent plan would recreate them (`9 to add`):

```bash
aws ec2 describe-vpcs --filters "Name=tag:Project,Values=platform-iac" --query 'Vpcs[].VpcId'
aws ec2 describe-instances --filters "Name=tag:Project,Values=platform-iac" "Name=instance-state-name,Values=pending,running,stopping,stopped" --query 'Reservations[].Instances[].InstanceId'
aws s3 ls
terraform plan
```

### CI Manual Cleanup

Trigger **Actions → Terraform Platform CI/CD → Run workflow**, choose `action = destroy`, and approve the `production` environment deployment gate.

---

## 6. Rollback Procedure

If a change causes an unintended modification or failure:

1. **Revert the offending commit in Git:**
   ```bash
   git revert <bad-commit-sha>
   git push origin HEAD:rollback/<short-description>
   ```
2. **Open a Pull Request to `main`:**
   - The `plan` job automatically runs `terraform fmt -check`, `terraform validate`, and `terraform plan`, posting the exact diff back to the previous configuration on the PR.
3. **Review and Approve:**
   - Confirm the PR plan restores the expected resource attributes (or safely replaces/destroys only the bad change), merge the PR, and approve the `production` deployment in the GitHub Actions UI.
4. **If a state lock was left behind by an interrupted run:**
   - Verify no other apply is active, then release the stale lock with:
     ```bash
     terraform force-unlock <LOCK_ID>
     ```
5. **If full teardown is required during an incident:**
   - Run `terraform destroy` locally (or trigger `workflow_dispatch` with `action=destroy`) and verify all resources are cleared before re-applying the last known-good commit.
