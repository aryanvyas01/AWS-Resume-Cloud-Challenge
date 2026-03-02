# 1. Create the HTTP API Gateway
resource "aws_apigatewayv2_api" "resume_api" {
  name          = "resume-visitor-counter"
  protocol_type = "HTTP"

  # We will configure CORS right here in a moment!
  cors_configuration {
    allow_headers = ["content-type"]
    allow_methods = ["POST", "OPTIONS" , "GET"]
    allow_origins = ["*"] # We need to fill this in!
  }
}

# 2. Connect the API to your Lambda function
resource "aws_apigatewayv2_integration" "lambda_integration" {
  api_id           = aws_apigatewayv2_api.resume_api.id
  integration_type = "AWS_PROXY"

  integration_uri        = aws_lambda_function.visitor_counter.invoke_arn
  integration_method     = "POST"
  payload_format_version = "2.0"
}

# 3. Define the Route (e.g., what happens when you visit /count)
resource "aws_apigatewayv2_route" "default_route" {
  api_id    = aws_apigatewayv2_api.resume_api.id
  route_key = "ANY /count" # Your Javascript will make a request to this path
  target    = "integrations/${aws_apigatewayv2_integration.lambda_integration.id}"
}

# 4. Deploy the API 
resource "aws_apigatewayv2_stage" "default_stage" {
  api_id      = aws_apigatewayv2_api.resume_api.id
  name        = "$default"
  auto_deploy = true
}

# 5. Give API Gateway permission to trigger your Lambda function
resource "aws_lambda_permission" "api_gw" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.visitor_counter.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.resume_api.execution_arn}/*/*"
}

# Output the URL so you can use it in your Javascript
output "api_url" {
  value = "${aws_apigatewayv2_api.resume_api.api_endpoint}/count"
}