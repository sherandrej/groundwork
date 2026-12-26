# Runs against a mocked provider: no AWS account needed.
mock_provider "aws" {
  mock_data "aws_iam_policy_document" {
    defaults = { json = "{}" }
  }
}

run "closed_by_default" {
  command = plan

  assert {
    condition     = length(module.host.public_ports) == 0
    error_message = "The demo host must not open ports by default."
  }

  assert {
    condition     = length(module.network.public_subnet_ids) == 2
    error_message = "Expected one public subnet per zone."
  }
}

run "opens_only_requested_ports" {
  command = plan
  variables { public_tcp_ports = [80, 443] }

  assert {
    condition     = module.host.public_ports == toset(["80", "443"])
    error_message = "Only the requested ports may be open."
  }
}

run "rejects_public_ssh" {
  command = plan
  variables { public_tcp_ports = [22] }
  expect_failures = [var.public_tcp_ports]
}
