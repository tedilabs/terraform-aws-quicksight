mock_provider "aws" {
  mock_data "aws_caller_identity" {
    defaults = { account_id = "222222222222" }
  }
}

mock_provider "telemetry" {}

variables {
  name           = "arn-test"
  region         = "us-east-1"
  telemetry      = { enabled = false }
  resource_group = { enabled = false }
  type           = "S3"
  parameters     = { manifest_file_location = "s3://example/manifest.json" }
}

run "omitted_role" {
  command = plan
}

run "commercial_role" {
  command = plan

  variables {
    parameters = { manifest_file_location = "s3://example/manifest.json", iam_role = "arn:aws:iam::123456789012:role/path/example" }
  }
}

run "govcloud_role" {
  command = plan

  variables {
    parameters = { manifest_file_location = "s3://example/manifest.json", iam_role = "arn:aws-us-gov:iam::123456789012:role/path/example" }
  }
}

run "china_role" {
  command = plan

  variables {
    parameters = { manifest_file_location = "s3://example/manifest.json", iam_role = "arn:aws-cn:iam::123456789012:role/path/example" }
  }
}

run "malformed" {
  command = plan

  variables {
    parameters = { manifest_file_location = "s3://example/manifest.json", iam_role = "not-an-arn" }
  }

  expect_failures = [var.parameters]
}

run "wrong_service" {
  command = plan

  variables {
    parameters = { manifest_file_location = "s3://example/manifest.json", iam_role = "arn:aws:s3:us-east-1:123456789012:role/example" }
  }

  expect_failures = [var.parameters]
}

run "wrong_resource" {
  command = plan

  variables {
    parameters = { manifest_file_location = "s3://example/manifest.json", iam_role = "arn:aws:iam::123456789012:user/example" }
  }

  expect_failures = [var.parameters]
}

run "empty_role" {
  command = plan

  variables {
    parameters = { manifest_file_location = "s3://example/manifest.json", iam_role = "arn:aws:iam::123456789012:role/" }
  }

  expect_failures = [var.parameters]
}

run "null_role" {
  command = plan

  variables {
    parameters = { manifest_file_location = "s3://example/manifest.json", iam_role = null }
  }

  expect_failures = [var.parameters]
}
