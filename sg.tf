# ALB Security Group
resource "aws_security_group" "alb_sg" {
  name = "alb-sg"
  description = "Public ALB SG"
  vpc_id = module.vpc.vpc_id
}

# ALB Ingress (Internet → ALB)
resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb_sg.id
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

# ALB Egress (ALB → Anywhere)
resource "aws_vpc_security_group_ingress_rule" "alb_all_out" {
  security_group_id = aws_security_group.alb_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# ECS Service Security Group
resource "aws_security_group" "ecs_sg" {
  name = "ecs-sg"
  vpc_id = module.vpc.vpc_id
  description = "ECS Service SG"
}

# ECS Ingress (ALB → ECS)
resource "aws_vpc_security_group_ingress_rule" "ecs_from_alb" {
  security_group_id = aws_security_group.ecs_sg.id
  from_port         = 8080
  to_port           = 8080
  ip_protocol       = "tcp"
  referenced_security_group_id = aws_security_group.alb_sg.id
}

# ECS Egress (ECS → Anywhere)
resource "aws_vpc_security_group_ingress_rule" "ecs_all_out" {
  security_group_id = aws_security_group.ecs_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

# RDS Security Group
resource "aws_security_group" "rds_sg" {
  name        = "rds-sg"
  description = "RDS MySQL SG"
  vpc_id      = module.vpc.vpc_id
}

# RDS Ingress (ECS → RDS)
resource "aws_vpc_security_group_ingress_rule" "rds_from_ecs" {
  security_group_id            = aws_security_group.rds_sg.id
  from_port                    = 3306
  to_port                      = 3306
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.ecs_sg.id
}

# RDS Egress (RDS → Anywhere)
resource "aws_vpc_security_group_egress_rule" "rds_all_out" {
  security_group_id = aws_security_group.rds_sg.id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
