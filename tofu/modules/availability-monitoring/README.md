# Availability monitoring module

Creates a Route 53 HTTP(S) health check, CloudWatch alarm, SNS topic, and one email subscription per address.

**Important:** Route 53 health-check metrics are published to CloudWatch in `us-east-1`, not `eu-central-1`. Configure the root module with both AWS providers and pass the alias to this module. Your EC2 resources can remain in `eu-central-1`.

```hcl
provider "aws" {
  region = "eu-central-1"
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "availability_monitoring" {
  source = "../modules/availability-monitoring"
  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }

  name                   = "vervium-cloud-ai"
  ip                     = module.vervium_ec2.ip
  host                   = null
  port                   = 8080
  path                   = "/"
  scheme                 = "http"
  alerts_email_addresses = ["nandhashail@gmail.com"]
}
```

Run `tofu fmt -recursive`, `tofu init`, `tofu validate`, and `tofu plan` from the root `tofu/live` directory. Each SNS email recipient must confirm their subscription before receiving alerts. The endpoint must be publicly reachable by Route 53 health checkers.

## Your Windows PowerShell project directory

```powershell
cd "C:\Nandha\Personal\AWS\devops\devops_foundations_day_2_7773006\tofu\live"
tofu fmt -recursive
tofu init
tofu validate
tofu plan -out=tfplan
tofu apply tfplan
```
