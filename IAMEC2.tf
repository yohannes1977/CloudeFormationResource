
variable "iam_role_name" {
  description = "Name for the EC2 IAM role"
  type        = string
  default     = "tf-ec2-role"
}

variable "attach_ssm" {
  description = "Attach AmazonSSMManagedInstanceCore policy for Session Manager/SSM"
  type        = bool
  default     = true
}

variable "attach_s3_readonly" {
  description = "Attach AmazonS3ReadOnlyAccess policy to the role"
  type        = bool
  default     = false
}

resource "aws_iam_role" "ec2_role" {
  name = var.iam_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.iam_role_name}-profile"
  role = aws_iam_role.ec2_role.name
}

resource "aws_iam_role_policy_attachment" "ssm_attach" {
  count      = var.attach_ssm ? 1 : 0
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "s3_ro_attach" {
  count      = var.attach_s3_readonly ? 1 : 0
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

output "iam_role_arn" {
  description = "ARN of the EC2 IAM role"
  value       = aws_iam_role.ec2_role.arn
}

output "iam_instance_profile_name" {
  description = "Name of the created instance profile"
  value       = aws_iam_instance_profile.ec2_profile.name
}

