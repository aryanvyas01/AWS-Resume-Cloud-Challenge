# Define the access rules
data "aws_iam_policy_document" "allow_cloudfront_access" {
  statement {
    actions   = ["s3:GetObject"]
    # The /* means "apply this to all files inside the bucket"
    resources = ["${aws_s3_bucket.resume_website.arn}/*"] 

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    # This security condition ensures ONLY your specific CloudFront distribution can access it
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.s3_distribution.arn] 
    }
  }
}


#-------------------------------------------------------------------------------------------------------


# 1. Create the IAM Role for Lambda
resource "aws_iam_role" "lambda_exec_role" {
  name = "serverless_lambda_role"

  # This "Assume Role Policy" tells AWS that Lambda is allowed to wear this uniform
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

# 2. Create the Policy (the "badge" with specific rules)
resource "aws_iam_policy" "dynamodb_access" {
  name        = "lambda_dynamodb_access"
  description = "Allows Lambda to update the visitor count in DynamoDB"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        # Allow Lambda to write logs to CloudWatch (helpful for debugging)
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Effect   = "Allow",
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        # Allow Lambda to update the specific DynamoDB table
        Action = [
          "dynamodb:UpdateItem",
          "dynamodb:GetItem"
        ],
        Effect   = "Allow",
        Resource = aws_dynamodb_table.visitor_count.arn
      }
    ]
  })
}

# 3. Attach the Policy (badge) to the Role (uniform)
resource "aws_iam_role_policy_attachment" "lambda_dynamodb_attach" {
  role       = aws_iam_role.lambda_exec_role.name
  policy_arn = aws_iam_policy.dynamodb_access.arn
}