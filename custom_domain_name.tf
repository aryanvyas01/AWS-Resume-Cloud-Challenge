# Create a secondary provider specifically for us-east-1
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

# Request the SSL certificate
resource "aws_acm_certificate" "resume_cert" {
  provider          = aws.us_east_1 # Tells Terraform to use the aliased provider
  domain_name       = "aryan-vyas-resume.com" # Replace with your actual domain
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}