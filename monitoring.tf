# lab5

resource "aws_cloudwatch_dashboard" "ghost" {
  dashboard_name = "ghost-dashboard"

  dashboard_body = jsonencode({
    widgets = [

      # EC2 - Average CPU Utilization
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title   = "EC2 Average CPU Utilization"
          view    = "timeSeries"
          stacked = false
          region  = var.aws_region

          metrics = [
            [
              "AWS/EC2",
              "CPUUtilization",
              "AutoScalingGroupName",
              aws_autoscaling_group.ghost_ec2_pool.name
            ]
          ]

          stat = "Average"
        }
      },

      # ECS CPU Utilization
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "ECS Service CPU Utilization"
          view   = "timeSeries"
          region = var.aws_region

          metrics = [
            [
              "AWS/ECS",
              "CPUUtilization",
              "ClusterName",
              aws_ecs_cluster.ghost.name,
              "ServiceName",
              aws_ecs_service.ghost.name
            ]
          ]

          stat = "Average"
        }
      },

      # ECS Running Tasks
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "ECS Running Tasks Count"
          view   = "timeSeries"
          region = var.aws_region

          metrics = [
            [
              "AWS/ECS",
              "RunningTaskCount",
              "ClusterName",
              aws_ecs_cluster.ghost.name,
              "ServiceName",
              aws_ecs_service.ghost.name
            ]
          ]

          stat = "Average"
        }
      },

      # EFS Client Connections
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "EFS Client Connections"
          view   = "timeSeries"
          region = var.aws_region

          metrics = [
            [
              "AWS/EFS",
              "ClientConnections",
              "FileSystemId",
              aws_efs_file_system.ghost_content.id
            ]
          ]

          stat = "Average"
        }
      },

      # EFS Storage
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6

        properties = {
          title  = "EFS Storage Bytes"
          view   = "timeSeries"
          region = var.aws_region

          metrics = [
            [
              "AWS/EFS",
              "StorageBytes",
              "FileSystemId",
              aws_efs_file_system.ghost_content.id,
              "StorageClass",
              "Total"
            ]
          ]

          stat = "Average"
        }
      },

      # RDS Database Connections
      {
        type   = "metric"
        x      = 12
        y      = 12
        width  = 12
        height = 6

        properties = {
          title  = "RDS Database Connections"
          view   = "timeSeries"
          region = var.aws_region

          metrics = [
            [
              "AWS/RDS",
              "DatabaseConnections",
              "DBInstanceIdentifier",
              aws_db_instance.ghost.id
            ]
          ]

          stat = "Average"
        }
      },

      # RDS CPU
      {
        type   = "metric"
        x      = 0
        y      = 18
        width  = 12
        height = 6

        properties = {
          title  = "RDS CPU Utilization"
          view   = "timeSeries"
          region = var.aws_region

          metrics = [
            [
              "AWS/RDS",
              "CPUUtilization",
              "DBInstanceIdentifier",
              aws_db_instance.ghost.id
            ]
          ]

          stat = "Average"
        }
      },

      # RDS Read IOPS
      {
        type   = "metric"
        x      = 12
        y      = 18
        width  = 12
        height = 6

        properties = {
          title  = "RDS Read IOPS"
          view   = "timeSeries"
          region = var.aws_region

          metrics = [
            [
              "AWS/RDS",
              "ReadIOPS",
              "DBInstanceIdentifier",
              aws_db_instance.ghost.id
            ]
          ]

          stat = "Average"
        }
      },

      # RDS Write IOPS
      {
        type   = "metric"
        x      = 0
        y      = 24
        width  = 12
        height = 6

        properties = {
          title  = "RDS Write IOPS"
          view   = "timeSeries"
          region = var.aws_region

          metrics = [
            [
              "AWS/RDS",
              "WriteIOPS",
              "DBInstanceIdentifier",
              aws_db_instance.ghost.id
            ]
          ]

          stat = "Average"
        }
      }

    ]
  })
}