resource "aws_dynamodb_table" "tf_users" {
  name         = "tf-users"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "userId"

  attribute {
    name = "userId"
    type = "S"
  }

  tags = {
    Name        = "tf-users"
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}
