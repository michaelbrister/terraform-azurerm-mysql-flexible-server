variable "administrator_password" {
  description = "Write-only server administrator password."
  type        = string
  nullable    = false
  ephemeral   = true
  sensitive   = true
  validation {
    condition     = length(var.administrator_password) >= 12 && length(var.administrator_password) <= 128
    error_message = "Use 12 to 128 characters and meet the engine complexity policy."
  }
}
