data "archive_file" "lambda_zip" {
  type        = "zip"
  source_dir = "${path.module}/../lambda-function"
  output_path = "${path.module}/lambda-function.zip"
}

resource "aws_lambda_function" "get_all_element" {
  function_name    = "get_all_element_function"
  role             = "arn:aws:iam::291796570475:role/PowerUserRole"
  runtime          = "nodejs22.x"
  handler          = "get_all_element.handler"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
}

resource "aws_lambda_function" "upload_image" {
  function_name    = "upload_image"
  role             = "arn:aws:iam::291796570475:role/PowerUserRole"
  runtime          = "nodejs22.x"
  handler          = "upload_image.handler"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
}

resource "aws_lambda_function" "add_element" {
  function_name    = "add_element"
  role             = "arn:aws:iam::291796570475:role/PowerUserRole"
  runtime          = "python3.12"
  handler          = "add_element.lambda_handler"
  filename         = data.archive_file.lambda_zip.output_path
  source_code_hash = data.archive_file.lambda_zip.output_base64sha256
}
