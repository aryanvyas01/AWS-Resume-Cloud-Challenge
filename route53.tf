/*

# Find your existing Route 53 Hosted Zone (created when you registered the domain)
data "aws_route53_zone" "primary" {
  name         = "aryan-vyas-resume.com"
  private_zone = false
}

# 1. Create the DNS record to prove to ACM that you own the domain
resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.resume_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = data.aws_route53_zone.primary.zone_id
}

# Tell Terraform to wait for the certificate to be fully validated
resource "aws_acm_certificate_validation" "cert_validation" {
  provider                = aws.us_east_1
  certificate_arn         = aws_acm_certificate.resume_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.cert_validation : record.fqdn]
}

# 2. Point your custom domain to the CloudFront distribution
resource "aws_route53_record" "website_url" {
  zone_id = data.aws_route53_zone.primary.zone_id
  name    = "aryan-vyas-resume.com"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.s3_distribution.domain_name
    zone_id                = aws_cloudfront_distribution.s3_distribution.hosted_zone_id
    evaluate_target_health = false
  }
}

*/