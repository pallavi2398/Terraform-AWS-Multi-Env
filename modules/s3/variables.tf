variable "s3_bucket_name"{
    description = "Stores the name of s3 bucket"
    default = "pallavi-bucket"
    type = string
}

variable "env" {
  
  description = "This variable holds the environment"
  default = "dev"
  type = string
}

variable "bucket_count" {
    description = "This variable contains the number of buckets to be created"
    type = number
  
}