# CloudWatch Alarm for high CPU usage on EC2 instance
...existing code...

# SNS Topic for notifications
resource "aws_sns_topic" "alerts" {
    name = "ec2-alerts"
}

# SNS Topic Subscription (email example)
resource "aws_sns_topic_subscription" "alerts_email" {
    topic_arn = aws_sns_topic.alerts.arn
    protocol  = "email"
    endpoint  = "your-email@example.com"
}

# Example EC2 Instance
data "aws_instances" "proxy" {
    filter {
        name   = "tag:Name"
        values = ["proxy*"]
    }
}

resource "aws_cloudwatch_metric_alarm" "high_cpu" {
    alarm_name          = "ec2-high-cpu-usage"
    comparison_operator = "GreaterThanThreshold"
    evaluation_periods  = "2"
    metric_name         = "CPUUtilization"
    namespace           = "AWS/EC2"
    period              = "300"
    statistic           = "Average"
    threshold           = "80"
    alarm_description   = "Alert when CPU exceeds 80%"
    treat_missing_data  = "notBreaching"

    dimensions = {
        InstanceId = data.aws_instances.proxy.ids[0]
    }

    alarm_actions = [aws_sns_topic.alerts.arn]
}