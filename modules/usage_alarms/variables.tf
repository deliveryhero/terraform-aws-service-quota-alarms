variable "disabled_services" {
  description = "List of services to disable. See supported-metrics.yaml for list"
  default     = []
  type        = list(string)
}

variable "disabled_alarms" {
  description = "List of alarms to disable. See supported-metrics.yaml for list, it should be the YAML key, e.g. AWSUsage-CallCount-NoneBatchGetImageECRAPI"
  default     = []
  type        = list(string)
}

variable "cloudwatch_alarm_actions" {
  description = "Actions for all cloudwatch alarms. e.g. an SNS topic ARN"
  default     = []
  type        = list(string)
}

variable "enabled" {
  description = "If set to false no cloudwatch alarms will be created"
  default     = true
  type        = bool
}

variable "metric_data_file" {
  description = "Path to YAML file containing the metrics to create alarms for. By default the one contained in the module will be used."
  default     = null
  type        = string
}

variable "alarm_name_prefix" {
  description = "A string prefix for all cloudwatch alarms"
  default     = "ServiceQuota"
  type        = string
}

variable "cloudwatch_alarm_threshold" {
  description = "The threshold for all cloudwatch alarms. This is a percentage of the limit so should be between 1-100"
  default     = 80
  type        = number
}

variable "tags" {
  description = "Tags to add to all cloudwatch alarms"
  type        = map(string)
  default     = {}
}

variable "alarm_overrides" {
  description = "Per-alarm overrides for period (seconds), evaluation_periods and datapoints_to_alarm, keyed by alarm name (the YAML key in supported-metrics.yaml, e.g. AWSUsage-ResourceCount-NoneNumberOfMessagesPublishedPerAccountSNSResource). Alarms not listed use period 300, evaluation_periods 1 and datapoints_to_alarm 1"
  default     = {}
  type = map(object({
    period              = optional(number, 300)
    evaluation_periods  = optional(number, 1)
    datapoints_to_alarm = optional(number, 1)
  }))

  validation {
    condition     = alltrue([for o in values(var.alarm_overrides) : o.datapoints_to_alarm >= 1 && o.evaluation_periods >= 1 && o.datapoints_to_alarm <= o.evaluation_periods])
    error_message = "Each override must satisfy 1 <= datapoints_to_alarm <= evaluation_periods."
  }

  validation {
    condition     = alltrue([for o in values(var.alarm_overrides) : contains([10, 30], o.period) || (o.period >= 60 && o.period % 60 == 0)])
    error_message = "Each override period must be 10, 30 or a multiple of 60 seconds."
  }
}
