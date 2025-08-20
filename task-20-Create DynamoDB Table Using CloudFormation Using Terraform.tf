# main.tf

# Configure the AWS Provider
provider "aws" {
  region = "us-east-1" # Or your desired region
}

# --- Section 1: CloudFormation Stack ---
# This resource creates a CloudFormation stack to provision the DynamoDB table.
resource "aws_cloudformation_stack" "nautilus_dynamodb_stack" {
  name         = "nautilus-dynamodb-stack"
  template_body = local.cf_template_body

  # Pass the DynamoDB table name as a parameter to the CloudFormation template.
  parameters = {
    DynamoDBTableName = var.KKE_DYNAMODB_TABLE_NAME
  }

  # Ignore changes to the 'parameters' attribute in the state file.
  lifecycle {
    ignore_changes = [
      parameters,
    ]
  }
}

# variables.tf

# Define a variable for the DynamoDB table name.
variable "KKE_DYNAMODB_TABLE_NAME" {
  description = "The name for the DynamoDB table."
  type        = string
  default     = "nautilus-cf-dynamodb-table"
}

# locals.tf

# This local variable stores the CloudFormation template as a JSON string.
locals {
  cf_template_body = jsonencode({
    "AWSTemplateFormatVersion" : "2010-09-09",
    "Description" : "CloudFormation template to create a DynamoDB table.",
    "Parameters" : {
      "DynamoDBTableName" : {
        "Type" : "String",
        "Description" : "Name of the DynamoDB table.",
        "Default" : "nautilus-cf-dynamodb-table"
      }
    },
    "Resources" : {
      "DynamoDBTable" : {
        "Type" : "AWS::DynamoDB::Table",
        "Properties" : {
          "TableName" : { "Ref" : "DynamoDBTableName" },
          "AttributeDefinitions" : [
            {
              "AttributeName" : "Id",
              "AttributeType" : "S"
            }
          ],
          "KeySchema" : [
            {
              "AttributeName" : "Id",
              "KeyType" : "HASH"
            }
          ],
          "ProvisionedThroughput" : {
            "ReadCapacityUnits" : 5,
            "WriteCapacityUnits" : 5
          }
        }
      }
    }
  })
}

# outputs.tf

# Output the CloudFormation stack name.
output "KKE_stack_name" {
  value       = aws_cloudformation_stack.nautilus_dynamodb_stack.name
  description = "The name of the created CloudFormation stack."
}

#terraform init
#terraform apply -var="KKE_DYNAMODB_TABLE_NAME=devops-cf-dynamodb-table"