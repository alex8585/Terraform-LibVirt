variable "vms" {
  description = "Map of VMs to create"
  type = map(object({
    hostname = string
    ip       = string
    memory   = number
    vcpu     = number
  }))
}

variable "password_hash" {
  description = "Password hash for ubuntu user"
  type        = string
  default     = "$6$idf2atR1wOGrbt1M$LWSVtGdBEe6acqdEuWUWnTIkcmMHG172dtXoWphUJMig4Ro.rxxHufP9B/gnFt5S8fwcLxFiZBN7vJfLdz7/3/"
}
