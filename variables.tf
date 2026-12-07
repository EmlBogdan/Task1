variable "AZs" {
  type    = list(string)
  default = ["us-east-1a", "us-east-1b"]
}

variable "Public_CIDRs" {
  type    = list(string)
  default = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "Private_CIDRs" {
  type    = list(string)
  default = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "DB_CIDRs" {
  type    = list(string)
  default = ["10.0.5.0/24", "10.0.6.0/24"]
}

variable "Bastion_subnet" {
  type    = string
  default = "Bastion_subnet"
}

variable "Nat_subnet" {
  type    = string
  default = "Nat_subnet"
}

variable "Application_subnet" {
  type    = string
  default = "Application_subnet"
}

variable "DB_subnet" {
  type    = string
  default = "DB_subnet"
}

variable "my_ip" {
  type        = string
  description = "Allow my SSH"
}

variable "allowed_static_ips" {
  description = "List of ZScaler IP's"
  type        = list(string)
  default     = []
}
