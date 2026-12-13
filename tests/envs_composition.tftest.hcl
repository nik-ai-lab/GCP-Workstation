mock_provider "google" {}

variables {
  project_id        = "test-project-123"
  workstation_users = ["user:dev@example.com"]
}

run "dev_environment_plan" {
  command = plan

  module {
    source = "./envs/dev"
  }

  assert {
    condition     = output.instance_name == "ws-dev"
    error_message = "Expected dev environment instance name to be ws-dev."
  }

  assert {
    condition     = strcontains(output.iap_ssh_command, "--tunnel-through-iap")
    error_message = "Expected dev environment SSH output to enforce IAP tunneling."
  }
}

run "ai_environment_plan" {
  command = plan

  module {
    source = "./envs/ai"
  }

  assert {
    condition     = output.instance_name == "ws-ai"
    error_message = "Expected ai environment instance name to be ws-ai."
  }

  assert {
    condition     = strcontains(output.iap_ssh_command, "--tunnel-through-iap")
    error_message = "Expected ai environment SSH output to enforce IAP tunneling."
  }
}

run "prod_environment_plan" {
  command = plan

  module {
    source = "./envs/prod"
  }

  assert {
    condition     = output.instance_name == "ws-prod"
    error_message = "Expected prod environment instance name to be ws-prod."
  }

  assert {
    condition     = strcontains(output.iap_ssh_command, "--tunnel-through-iap")
    error_message = "Expected prod environment SSH output to enforce IAP tunneling."
  }
}

run "free_environment_plan" {
  command = plan

  module {
    source = "./envs/free"
  }

  assert {
    condition     = output.instance_name == "ws-free"
    error_message = "Expected free environment instance name to be ws-free."
  }

  assert {
    condition     = strcontains(output.iap_ssh_command, "--tunnel-through-iap")
    error_message = "Expected free environment SSH output to enforce IAP tunneling."
  }
}

run "free_environment_rejects_non_free_tier_region" {
  command = plan

  module {
    source = "./envs/free"
  }

  variables {
    region = "europe-west1"
  }

  expect_failures = [
    var.region,
  ]
}
