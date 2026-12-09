variable "yaml_directories" {
  description = "List of paths to YAML directories. Data model files (`*.yml`, `*.yaml`) are merged into the data model, file templates (`*.tftpl`) are made available to templates of type `file`."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "yaml_files" {
  description = "List of paths to YAML files. Data model files are merged into the data model, file templates (`*.tftpl`) are made available to templates of type `file`."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "yaml_strings" {
  description = "List of YAML strings, merged into the data model after the YAML files, e.g. a data model rendered by another module."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "model" {
  description = "As an alternative to YAML files, a native Terraform data structure can be provided as well."
  type        = map(any)
  default     = {}
  nullable    = false
}

variable "managed_device_groups" {
  description = "List of device group names to be managed. By default all device groups will be managed."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "managed_devices" {
  description = "List of device names to be managed. By default all devices will be managed."
  type        = list(string)
  default     = []
  nullable    = false
}

variable "save_config" {
  description = "Write changes to startup-config on all devices."
  type        = bool
  default     = false
  nullable    = false
}

variable "write_model_file" {
  description = "Write the rendered data model to a single YAML file, e.g. for validation, testing and troubleshooting. Value is a path relative to the root module. Set to an empty string to disable."
  type        = string
  default     = "model.yaml"
  nullable    = false
}
