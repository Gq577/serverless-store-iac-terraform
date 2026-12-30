resource "aws_cognito_user_pool" "spa_pool" {
  name = "spa-user-pool"

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  admin_create_user_config {
    allow_admin_create_user_only = true
  }

  password_policy {
    minimum_length    = 8
    require_lowercase = true
    require_numbers   = true
    require_symbols   = false
    require_uppercase = true
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }
}

resource "aws_cognito_user_pool_client" "spa_client" {
  name         = "spa-web-client"
  user_pool_id = aws_cognito_user_pool.spa_pool.id

  generate_secret = false

  explicit_auth_flows = [
    "ALLOW_USER_SRP_AUTH",
    "ALLOW_REFRESH_TOKEN_AUTH",
    "ALLOW_USER_PASSWORD_AUTH"
  ]

  prevent_user_existence_errors = "ENABLED"

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["email", "openid", "profile"]
  supported_identity_providers         = ["COGNITO"]

  callback_urls = ["https://${aws_cloudfront_distribution.cdn.domain_name}/full.html"]
  logout_urls   = ["https://${aws_cloudfront_distribution.cdn.domain_name}"]
}

resource "aws_cognito_user_pool_domain" "spa_domain" {
  domain       = "my-unique-spa-auth-domain"
  user_pool_id = aws_cognito_user_pool.spa_pool.id
}



data "aws_region" "current" {}