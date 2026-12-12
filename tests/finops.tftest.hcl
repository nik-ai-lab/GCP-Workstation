mock_provider "google" {}

variables {
  project_id  = "test-project-123"
  region      = "us-central1"
  policy_name = "ws-dev-schedule"
}

run "creates_nightly_stop_schedule_by_default" {
  command = plan

  module {
    source = "./modules/finops"
  }

  variables {
    vm_stop_schedule = "0 20 * * *"
    time_zone        = "Australia/Sydney"
  }

  assert {
    condition     = length(google_compute_resource_policy.instance_schedule) == 1
    error_message = "Expected instance schedule resource policy to be created."
  }

  assert {
    condition     = google_compute_resource_policy.instance_schedule[0].instance_schedule_policy[0].time_zone == "Australia/Sydney"
    error_message = "Expected configured time_zone to propagate to resource policy."
  }

  assert {
    condition     = google_compute_resource_policy.instance_schedule[0].instance_schedule_policy[0].vm_stop_schedule[0].schedule == "0 20 * * *"
    error_message = "Expected vm_stop_schedule cron expression to match."
  }

  assert {
    condition     = length(google_compute_resource_policy.instance_schedule[0].instance_schedule_policy[0].vm_start_schedule) == 0
    error_message = "Expected vm_start_schedule to remain unset by default."
  }
}

run "invalid_cron_rejected" {
  command = plan

  module {
    source = "./modules/finops"
  }

  variables {
    vm_stop_schedule = "not-a-cron"
  }

  expect_failures = [
    var.vm_stop_schedule,
  ]
}
