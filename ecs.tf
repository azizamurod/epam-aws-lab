resource "aws_ecs_cluster" "ghost" {

  name = "ghost"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }
}

resource "aws_cloudwatch_log_group" "ghost" {
  name              = "/ecs/ghost"
  retention_in_days = 7
}

resource "aws_ecs_task_definition" "ghost" {

  family                   = "task_def_ghost"
  requires_compatibilities = ["FARGATE"]

  network_mode = "awsvpc"

  cpu    = "256"
  memory = "1024"

  execution_role_arn = aws_iam_role.ghost_ecs.arn
  task_role_arn      = aws_iam_role.ghost_ecs.arn

  container_definitions = jsonencode([
    {
      name      = "ghost_container"
      image     = "${aws_ecr_repository.ghost.repository_url}:4.12.1"
      essential = true

      portMappings = [
        {
          containerPort = 2368
          hostPort      = 2368
        }
      ]

      mountPoints = [
        {
          sourceVolume  = "ghost_volume"
          containerPath = "/var/lib/ghost/content"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          awslogs-group         = aws_cloudwatch_log_group.ghost.name
          awslogs-region        = "us-east-1"
          awslogs-stream-prefix = "ecs"
        }
      }

      environment = [
        {
          name  = "database__client"
          value = "mysql"
        },
        {
          name  = "database__connection__host"
          value = aws_db_instance.ghost.address
        },
        {
          name  = "database__connection__user"
          value = "ghost"
        },
        {
          name  = "database__connection__password"
          value = aws_ssm_parameter.db_password.value
        },
        {
          name  = "database__connection__database"
          value = "ghost"
        },
        {
          name  = "url"
          value = "http://${aws_lb.ghost.dns_name}"
        }
      ]
    }
  ])

  volume {
    name = "ghost_volume"

    efs_volume_configuration {
      file_system_id = aws_efs_file_system.ghost_content.id

      transit_encryption = "ENABLED"
    }
  }

  depends_on = [
    aws_cloudwatch_log_group.ghost
  ]
}

resource "aws_ecs_service" "ghost" {

  name            = "ghost"
  cluster         = aws_ecs_cluster.ghost.id
  task_definition = aws_ecs_task_definition.ghost.arn

  desired_count = 1
  launch_type   = "FARGATE"

  network_configuration {
    assign_public_ip = false

    subnets = [
      for subnet in aws_subnet.ecs_private : subnet.id
    ]

    security_groups = [
      aws_security_group.fargate_pool.id
    ]
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.ghost_fargate.arn

    container_name = "ghost_container"
    container_port = 2368
  }

  depends_on = [
    aws_lb_listener.http
  ]
}