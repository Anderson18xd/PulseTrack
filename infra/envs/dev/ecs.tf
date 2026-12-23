data "aws_iam_policy_document" "ecs_tasks_trust" {
  statement {
    sid     = "ECSTasksTrust"
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ecs_task_exec" {
  name               = "${var.project}-${var.environment}-ecs-exec-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_trust.json
}

resource "aws_iam_role_policy_attachment" "ecs_task_exec_base" {
  role       = aws_iam_role.ecs_task_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

data "aws_iam_policy_document" "ecs_secrets_policy" {
  statement {
    sid     = "SsmReadOnly"
    effect  = "Allow"
    actions = ["ssm:GetParameters", "ssm:GetParameter"]
    resources = [
      module.ssm.arn_ssm
    ]
  }

  statement {
    sid     = "SecretsManagerReadOnly"
    effect  = "Allow"
    actions = ["secretsmanager:GetSecretValue"]
    resources = [
      module.secretsman.arn_secretsman
    ]
  }
}

resource "aws_iam_role_policy" "ecs_secrets" {
  name   = "ssm-and-secrets-access"
  role   = aws_iam_role.ecs_task_exec.id
  policy = data.aws_iam_policy_document.ecs_secrets_policy.json
}

resource "aws_iam_role" "ecs_task" {
  name               = "${var.project}-${var.environment}-ecs-task-role"
  assume_role_policy = data.aws_iam_policy_document.ecs_tasks_trust.json
}

data "aws_iam_policy_document" "ecs_task_policy" {
  statement {
    sid     = "DynamoDBOnlyPutScan"
    effect  = "Allow"
    actions = ["dynamodb:PutItem", "dynamodb:Scan"]
    resources = [
      module.dynamodb_table.dynamodb_table_arn
    ]
  }

  statement {
    sid     = "S3OnlyPut"
    effect  = "Allow"
    actions = ["s3:PutObject"]
    resources = [
      "${module.cloudfront.arn_s3_upload}/*"
    ]
  }
  statement {
    sid       = "KMSGenerateDataKeyForS3"
    effect    = "Allow"
    actions   = ["kms:GenerateDataKey", "kms:Decrypt"]
    resources = [module.kms.arn_kms]
  }
}

resource "aws_iam_role_policy" "ecs_task_policy" {
  name   = "dynamodb-and-s3-access"
  role   = aws_iam_role.ecs_task.id
  policy = data.aws_iam_policy_document.ecs_task_policy.json
}

data "aws_region" "region" {}

module "ecs" {
  source  = "terraform-aws-modules/ecs/aws"
  version = "7.9.0"

  cluster_name               = "${var.project}-${var.environment}-ecs"
  cluster_capacity_providers = ["FARGATE"]

  default_capacity_provider_strategy = {
    FARGATE = {
      weight = 50
      base   = 1
    }
  }

  services = {
    ecsdemo-frontend = {
      create_tasks_iam_role = false
      tasks_iam_role_arn    = aws_iam_role.ecs_task.arn
      cpu                   = 512
      memory                = 1024
      desired_count         = 1

      create_task_exec_iam_role = false
      task_exec_iam_role_arn    = aws_iam_role.ecs_task_exec.arn

      container_definitions = {
        ecs-sample = {
          cpu       = 512
          memory    = 1024
          essential = true
          image     = "${module.ecr.url_ecr}:v2.0.0"

          portMappings = [
            {
              name          = "http"
              containerPort = 8000
              hostPort      = 8000
              protocol      = "tcp"
            }
          ]
          environment = [
            { name = "TMPDIR", value = "/dev/shm" },
            { name = "DYNAMODB_TABLE", value = module.dynamodb_table.dynamodb_table_id },
            { name = "UPLOAD_BUCKET", value = module.cloudfront.id_s3_upload },
            { name = "AWS_REGION", value = data.aws_region.region.region }
          ]
          secrets = [
            {
              name      = "APP_ENV"
              valueFrom = module.ssm.arn_ssm
            },
            {
              name      = "APP_SECRET"
              valueFrom = module.secretsman.arn_secretsman
            }
          ]
        }
      }

      load_balancer = {
        service = {
          target_group_arn = module.alb.target_groups["app"].arn
          container_name   = "ecs-sample"
          container_port   = 8000
        }
      }

      subnet_ids = module.vpc.private_subnets

      security_group_ingress_rules = {
        alb_8000 = {
          description                  = "Allow traffic on port 8000 only from ALB"
          from_port                    = 8000
          to_port                      = 8000
          ip_protocol                  = "tcp"
          referenced_security_group_id = module.alb.security_group_id
        }
      }

      security_group_egress_rules = {
        all = {
          ip_protocol = "-1"
          cidr_ipv4   = "0.0.0.0/0"
        }
      }
    }
  }

  tags = {
    Project     = var.project
    ManagedBy   = "terraform"
    Environment = var.environment
  }
}
