variable "mgmt_profile" {
  type        = string
  description = "AWS CLI profile the provider uses; must point at the management account."
  default     = "mgmt-admin"
}

variable "lab_account_email" {
  type        = string
  description = "Email on the lab account; must match Organizations exactly. Set in terraform.tfvars, never in code."
  sensitive   = true
}

variable "allowed_regions" {
  type        = list(string)
  description = "Regions the lab account may use; feeds the region-lock SCP and later stacks."
  default     = ["us-west-2", "us-east-1"]

  validation {
    condition     = contains(var.allowed_regions, "us-west-2")
    error_message = "allowed_regions must include us-west-2. The state bucket and Identity Center live there."
  }
}

variable "alert_email" {
  type        = string
  description = "Email on which alerts will go to."
  sensitive   = true
}

variable "daily_budget_usd" {
  type        = number
  description = "Limit for the daily-leak budget, in USD. Re-set at the start of each project with a meter."
  default     = 6

  validation {
    condition     = var.daily_budget_usd > 0
    error_message = "daily_budget_usd must be more than 0."
  }
}

variable "monthly_budget_usd" {
  type        = number
  description = "Limit for the monthly-ceiling budget, in USD. Re-set at the start of each project with a meter."
  default     = 50

  validation {
    condition     = var.monthly_budget_usd > 0
    error_message = "monthly_budget_usd must be more than 0."
  }
}

variable "project_budget" {
  type = object({
    name         = string
    amount_usd   = number
    project_tags = list(string)
  })
  description = "Budget for the current project: its name, monthly limit in USD, and the Project tag values it counts."
  default = {
    name         = "network"
    amount_usd   = 40
    project_tags = ["network", "network-test"]
  }

  validation {
    condition     = var.project_budget.amount_usd > 0 && length(var.project_budget.project_tags) > 0
    error_message = "project_budget needs an amount over 0 and at least one Project tag value."
  }
}
