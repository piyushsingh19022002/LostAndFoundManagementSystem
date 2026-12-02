variable "mern_network_name" {
  description = "Shared Docker bridge network for Lost & Found MERN and Nagios"
  type        = string
  default     = "lostandfound_mern_network"
}

variable "mongo_volume_name" {
  description = "Persistent Docker volume for MongoDB (/data/db)"
  type        = string
  default     = "lostandfound_lostfound_mongo_data"
}

variable "nagios_data_volume_name" {
  description = "Persistent Docker volume for Nagios state and notification logs"
  type        = string
  default     = "nagios_lostfound_nagios_data"
}

variable "nagios_logs_volume_name" {
  description = "Persistent Docker volume for Nagios core logs"
  type        = string
  default     = "nagios_lostfound_nagios_logs"
}
