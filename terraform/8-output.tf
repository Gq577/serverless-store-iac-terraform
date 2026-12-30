output "cloudfront_url" {
  value       = "https://${aws_cloudfront_distribution.cdn.domain_name}"
  description = "Full HTTPS URL for the CloudFront distribution"
}

output "cognito_user_pool_id" {
  value = aws_cognito_user_pool.spa_pool.id
}

output "cognito_client_id" {
  value = aws_cognito_user_pool_client.spa_client.id
}

output "cognito_hosted_ui_domain" {
  value = "https://${aws_cognito_user_pool_domain.spa_domain.domain}.auth.${data.aws_region.current.name}.amazoncognito.com"
}