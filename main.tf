locals {
  env ={
    dev ={
        instance_count=2
        s3_bucket_count=1
        table_count=1
    }
    stg ={
        instance_count=3
        s3_bucket_count=1
        table_count=1
    }
    prd ={
        instance_count=4
        s3_bucket_count=1
        table_count=2
    }
  }
  current = lookup(local.env, terraform.workspace, local.env["dev"])
}

module "ec2" {
    source="./modules/ec2"
    env= terraform.workspace
    ec2_instance_count = local.current.instance_count
}

module "s3" {
    source="./modules/s3"
    env= terraform.workspace
    bucket_count = local.current.s3_bucket_count
}

module "dynamodb" {
    source="./modules/dynamodb"
    env= terraform.workspace
    dynamodb_count = local.current.table_count
}