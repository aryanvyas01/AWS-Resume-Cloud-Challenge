# 1. Zip the Python code
data "archive_file" "lambda_zip" {
  type        = "zip"
  source_file = "lambda_function.py"
  output_path = "lambda_function.zip"
}

# 2. Create the Lambda function
resource "aws_lambda_function" "visitor_counter" {
  filename         = data.archive_file.lambda_zip.output_path
  function_name    = "UpdateVisitorCount"
  role             = aws_iam_role.lambda_exec_role.arn
  handler          = "lambda_function.lambda_handler" # Tells AWS where to start executing
  runtime          = "python3.9" 
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
}