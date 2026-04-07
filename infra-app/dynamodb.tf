resource "aws_dynamodb_table" "basic-dynamodb-table" {
  name           = "${var.env}-infra-app-Table"
  billing_mode   = "PROVISIONED" //"PAY_PER_REQUEST"
  read_capacity  = 20
  write_capacity = 20
  hash_key       = var.hash_key

  attribute {
    name = var.hash_key
    type = "S"
  }
  tags = {
    Name = "{var.env}-infra-app-Table"
    Environment=var.env
  }
}
