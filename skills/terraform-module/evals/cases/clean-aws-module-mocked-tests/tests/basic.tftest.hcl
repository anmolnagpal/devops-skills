mock_provider "aws" {}

variables {
  name = "app-test"
}

run "secure_defaults" {
  command = plan

  assert {
    condition     = aws_s3_bucket_public_access_block.this[0].block_public_acls == true
    error_message = "The secure default must apply."
  }
}

run "disabled" {
  command = plan

  variables {
    enabled = false
  }

  assert {
    condition     = length(aws_s3_bucket_public_access_block.this) == 0
    error_message = "enabled = false must create nothing."
  }
}
