module "git-oidc" {
source = "terraform-aws-modules/iam/aws//modules/iam-github-oidc-provider"
version = "5.60.0"
}
resource "aws_iam_policy" "git_terraform_policy" {
name = "git-terraform-policy"
policy = jsonencode({
  Version = "2012-10-17"
  Statement = [

     {
        Sid    = "EC2"
        Effect = "Allow"
        Action = [
          "ec2:*"
        ]
        Resource = "*"
      },

      {
        Sid    = "EKS"
        Effect = "Allow"
        Action = [
          "eks:*"
        ]
        Resource = "*"
      },

      {
        Sid    = "IAM"
        Effect = "Allow"
        Action = [
          "iam:*"
        ]
        Resource = "*"
      },
   
      {
        Sid    = "AutoScaling"
        Effect = "Allow"
        Action = [
          "autoscaling:*"
        ]
        Resource = "*"
      },

      {
        Sid    = "ELB"
        Effect = "Allow"
        Action = [
          "elasticloadbalancing:*"
        ]
        Resource = "*"
      },

      {
        Sid    = "S3StateBucket"
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = "arn:aws:s3:::kunal-app-9547"
      },

      {
        Sid    = "S3StateObjects"
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ]
        Resource = "arn:aws:s3:::kunal-app-9547/*"
      },  

      {
        Sid    = "STS"
        Effect = "Allow"
        Action = [
          "sts:GetCallerIdentity"
        ]
        Resource = "*"
      }
]

})
}

module "git_terraform_role" {
source = "terraform-aws-modules/iam/aws//modules/iam-github-oidc-role"
version = "5.60.0"
name = "terraform-role"
subjects = [ "kunal723121/terraform-repo"  ]
policies = {
terraform = aws_iam_policy.git_terraform_policy.arn
}
}

resource "aws_iam_policy" "git_app_policy" {
name = "git-app-policy"

 policy = jsonencode({
    Version = "2012-10-17"
    
    Statement = [

       {
        Sid    = "EKS"
        Effect = "Allow"
        Action = [
          "eks:DescribeCluster"
        ]
        Resource = "*"
      }
    ]
  })
}

module "git_app_role" {
source = "terraform-aws-modules/iam/aws//modules/iam-github-oidc-role"
version = "5.60.0"
name = "app-role"
subjects = [ "kunal723121/app-repo" ]
policies = {
app = aws_iam_policy.git_app_policy.arn
}
}
