# Application Load Balancer Security Group
resource "aws_security_group" "alb" {
  name        = "online-boutique-alb-sg"
  description = "Allow HTTP traffic to Application Load Balancer"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow HTTP from Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "online-boutique-alb-sg"
    Project = "Online Boutique"
  }
}

# Allow ALB to reach Frontend NodePort
resource "aws_security_group_rule" "allow_alb_to_frontend" {
  type                     = "ingress"
  security_group_id        = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
  source_security_group_id = aws_security_group.alb.id

  from_port   = 30080
  to_port     = 30080
  protocol    = "tcp"
  description = "Allow ALB to access frontend NodePort"
}

# Application Load Balancer
resource "aws_lb" "main" {
  name               = "online-boutique-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]

  subnets = [
    aws_subnet.public_a.id,
    aws_subnet.public_b.id
  ]

  tags = {
    Name    = "online-boutique-alb"
    Project = "Online Boutique"
  }
}

# Frontend Target Group
resource "aws_lb_target_group" "frontend" {
  name        = "online-boutique-frontend"
  port        = 30080
  protocol    = "HTTP"
  vpc_id      = aws_vpc.main.id
  target_type = "instance"

  health_check {
    enabled             = true
    protocol            = "HTTP"
    path                = "/_healthz"
    port                = "traffic-port"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name    = "online-boutique-frontend-tg"
    Project = "Online Boutique"
  }
}

# ALB Listener
resource "aws_lb_listener" "frontend" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }
}

# Attach EKS Worker Nodes to Target Group
resource "aws_autoscaling_attachment" "frontend" {
  autoscaling_group_name = aws_eks_node_group.main.resources[0].autoscaling_groups[0].name
  lb_target_group_arn    = aws_lb_target_group.frontend.arn
}
