variable "name" {
  description = "Name used for the health check, alarm, and SNS topic."
  type        = string
}

variable "ip" {
  description = "Public IP address to check; either ip or host must be provided."
  type        = string
  default     = null
}

variable "host" {
  description = "DNS hostname to check; either host or ip must be provided."
  type        = string
  default     = null
}

variable "port" {
  description = "TCP port of the HTTP(S) endpoint."
  type        = number
  validation {
    condition     = var.port >= 1 && var.port <= 65535
    error_message = "port must be between 1 and 65535."
  }
}

variable "path" {
  description = "HTTP(S) resource path, starting with /."
  type        = string
  default     = "/"
  validation {
    condition     = startswith(var.path, "/")
    error_message = "path must start with /."
  }
}

variable "scheme" {
  description = "Health-check scheme: http or https."
  type        = string
  validation {
    condition     = contains(["http", "https"], lower(var.scheme))
    error_message = "scheme must be http or https."
  }
}

variable "alerts_email_addresses" {
  description = "Email addresses to subscribe to health-check failure notifications."
  type        = set(string)
  default     = []
}
