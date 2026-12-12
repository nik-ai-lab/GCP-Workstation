terraform {
  backend "gcs" {
    # Pass bucket during init: terraform init -backend-config="bucket=<your-tfstate-bucket>"
    prefix = "envs/prod"
  }
}
