resource "aws_key_pair" "bastion_key" {
  key_name   = "bastion_key"
  public_key = file("~/.ssh/id_ed25519_task.pub")
}

resource "aws_iam_role" "monitoring_host_role" {
  name = "Monitoring-host-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = "RoleForEC2"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_policy" "monitoring_host_policy" {
  name        = "cloudwatch-access-policy"
  description = "Provides permission to access CloudWatch"

  policy = jsonencode({
    "Version" : "2012-10-17",
    "Statement" : [
      {
        "Sid" : "AllowReadingMetricsFromCloudWatch",
        "Effect" : "Allow",
        "Action" : [
          "cloudwatch:DescribeAlarmsForMetric",
          "cloudwatch:DescribeAlarmHistory",
          "cloudwatch:DescribeAlarms",
          "cloudwatch:ListMetrics",
          "cloudwatch:GetMetricData",
          "cloudwatch:GetInsightRuleReport"
        ],
        "Resource" : "*"
      }
    ]
  })
}

resource "aws_iam_policy_attachment" "monitoring-host-attachment" {
  name       = "monitoring-host-attachment"
  roles      = [aws_iam_role.monitoring_host_role.name]
  policy_arn = aws_iam_policy.monitoring_host_policy.arn
}

resource "aws_iam_instance_profile" "monitoring_host_role_profile" {
  name = "monitoring_host_role_profile"
  role = aws_iam_role.monitoring_host_role.name

}
