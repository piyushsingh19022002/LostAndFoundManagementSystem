output "mern_network_id" {
  description = "ID of the shared MERN & Nagios Docker network"
  value       = docker_network.mern.id
}

output "mern_network_name" {
  description = "Name of the shared MERN & Nagios Docker network"
  value       = docker_network.mern.name
}

output "mongo_volume_name" {
  description = "Name of the MongoDB persistent volume"
  value       = docker_volume.mongo_data.name
}

output "nagios_data_volume_name" {
  description = "Name of the Nagios persistent data volume"
  value       = docker_volume.nagios_data.name
}

output "nagios_logs_volume_name" {
  description = "Name of the Nagios persistent logs volume"
  value       = docker_volume.nagios_logs.name
}
