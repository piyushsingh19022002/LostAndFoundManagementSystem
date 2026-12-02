# Terraform-managed shared infrastructure for Lost & Found MERN + Nagios

resource "docker_network" "mern" {
  name   = var.mern_network_name
  driver = "bridge"

  labels {
    label = "managed_by"
    value = "terraform"
  }

  labels {
    label = "project"
    value = "lostfound-devops-lab"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      labels,
      options,
      ipam_config,
    ]
  }
}

resource "docker_volume" "mongo_data" {
  name   = var.mongo_volume_name
  driver = "local"

  labels {
    label = "managed_by"
    value = "terraform"
  }

  labels {
    label = "project"
    value = "lostfound-devops-lab"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      labels,
    ]
  }
}

resource "docker_volume" "nagios_data" {
  name   = var.nagios_data_volume_name
  driver = "local"

  labels {
    label = "managed_by"
    value = "terraform"
  }

  labels {
    label = "project"
    value = "lostfound-devops-lab"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      labels,
    ]
  }
}

resource "docker_volume" "nagios_logs" {
  name   = var.nagios_logs_volume_name
  driver = "local"

  labels {
    label = "managed_by"
    value = "terraform"
  }

  labels {
    label = "project"
    value = "lostfound-devops-lab"
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      labels,
    ]
  }
}
