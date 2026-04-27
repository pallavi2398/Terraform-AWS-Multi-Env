variable "dynamodb_table_name" {
    description = "This variable holds the value of dynamodb table"
    default = "my-dynamodb-table"
    type = string
  
}

variable "env" {
  
  description = "This variable holds the environment"
  default = "dev"
  type = string
}

variable "dynamodb_count" {
    description = "This variable contains the number of dynabodb to be created"
    type = number
  
}