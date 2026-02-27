resource "aws_dynamodb_table" "basic-dynamodb-table" {
  name           = var.dynamo_table_name
  billing_mode   = "PROVISIONED"
  read_capacity  = 1
  write_capacity = 1
  hash_key       = "id"
  range_key      = "attribute_1"

  attribute {
    name = "id"
    type = "S"
  }

  attribute {
    name = "attribute_1"
    type = "S"
  }
}