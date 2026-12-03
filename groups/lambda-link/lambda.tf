resource "aws_lambda_function" "lambda_function" {
  function_name = local.common_resource_name
  image_uri     = "052582346341.dkr.ecr.${var.aws_region}.amazonaws.com/fsx_link:production"

  role = aws_iam_role.lambda_role.arn
  vpc_config {
    security_group_ids = [aws_security_group.fsx_lambda_link.id]
    subnet_ids         = data.aws_subnets.storage_subnets.ids
  }

  package_type = "Image"
  timeout      = 10
  kms_key_arn  = "arn:aws:kms:${var.aws_region}:052582346341:key/mrk-93bafd90d9eb47f2bf8ee83aa2f7dd9f"

}

resource "aws_lambda_resource_policy" "lambda_resource_policy" {
  resource_arn = aws_lambda_function.lambda_function.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "WorkloadFactoryAccess"
        Effect    = "Allow"
        Principal = {
          AWS = "arn:aws:iam::052582346341:user/proxy-forwarder"
        }
        Action = [
          "lambda:InvokeFunction",
          "lambda:GetFunction",
          "lambda:UpdateFunctionCode",
          "lambda:GetFunctionConfiguration"
        ]
        Resource = aws_lambda_function.lambda_function.arn
      }
    ]
  })
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.lambda_function.arn
}
