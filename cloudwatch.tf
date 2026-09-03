resource "aws_sns_topic" "high_cpu_sns" {
  name = "llm-test-ec2-high-cpu"
}

resource "aws_sns_topic_subscription" "my-sns-suscribtion" {
  topic_arn = aws_sns_topic.high_cpu_sns.arn
  protocol  = "email"
  endpoint  = "bieme@softserveinc.com"
}

resource "aws_cloudwatch_metric_alarm" "high_cpu_alarm" {
  alarm_name          = "high-cpu-alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 10
  statistic           = "Average"
  threshold           = 70
  alarm_description   = "Alarm when CPU utilization exceeds 70%"
  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.app_asg.name
  }

  alarm_actions = [aws_sns_topic.high_cpu_sns.arn]
}
