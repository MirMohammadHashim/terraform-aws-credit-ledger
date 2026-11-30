
resource "aws_dynamodb_table" "entries" {
  name         = "${var.project}-${var.environment}-entries"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "customer_id"
  range_key    = "entry_id"

  attribute {
    name = "customer_id"
    type = "S"
  }

  attribute {
    name = "entry_id"
    type = "S"
  }
}