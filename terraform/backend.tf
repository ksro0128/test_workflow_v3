# Terraform State Backend Configuration
# State는 S3 bucket에 저장되어 팀원들과 공유됩니다.
# 버킷: demodev-lab-terraform-states
# 경로: test_workflow_v3/<environment>/terraform.tfstate

terraform {
  backend "s3" {
    bucket = "demodev-lab-terraform-states"
    key    = "test_workflow_v3/demo/terraform.tfstate"
    region = "ap-northeast-2"
    encrypt = true
  }
}
