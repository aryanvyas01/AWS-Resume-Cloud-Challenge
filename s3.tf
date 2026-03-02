# Create the S3 bucket
resource "aws_s3_bucket" "resume_website" {
  bucket = "aryan-website-resume" # This must be globally unique across all of AWS
}

# Lock down the bucket to make it purely private
resource "aws_s3_bucket_public_access_block" "resume_bucket_access" {
  bucket = aws_s3_bucket.resume_website.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Attach the rules defined in iam file to the bucket
resource "aws_s3_bucket_policy" "attach_policy" {
  bucket = aws_s3_bucket.resume_website.id
  policy = data.aws_iam_policy_document.allow_cloudfront_access.json
}


resource "aws_s3_object" "resume_html" {
  bucket       = aws_s3_bucket.resume_website.id
  key          = "resume.html"
  source       = "resume.html"
  content_type = "text/html"
}

resource "aws_s3_object" "resume_css" {
  bucket       = aws_s3_bucket.resume_website.id
  key          = "resume.css"
  source       = "resume.css"
  content_type = "text/css"
}

resource "aws_s3_object" "resume_js" {
  bucket       = aws_s3_bucket.resume_website.id
  key          = "resume.js"
  source       = "resume.js"
  content_type = "application/javascript"
}