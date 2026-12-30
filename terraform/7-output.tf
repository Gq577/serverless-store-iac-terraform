output "cloudfront_url" {
  value       = "https://${aws_cloudfront_distribution.cdn.domain_name}"
  description = "Full HTTPS URL for the CloudFront distribution"
}