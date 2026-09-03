resource "aws_security_group" "monitor_sg" {
  name        = "monitor_sg"
  description = "Security group for bastion instance"
  vpc_id      = aws_vpc.main_vpc.id
  tags = {
    Name = "monitor_sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_monitor_bastion_ssh" {
  security_group_id = aws_security_group.monitor_sg.id
  cidr_ipv4         = "10.0.0.0/16"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "allow_monitor_grafana" {
  security_group_id = aws_security_group.monitor_sg.id
  cidr_ipv4         = "10.0.0.0/16"
  from_port         = 3000
  ip_protocol       = "tcp"
  to_port           = 3000
}

resource "aws_vpc_security_group_ingress_rule" "allow_monitor_prometheus" {
  security_group_id = aws_security_group.monitor_sg.id
  cidr_ipv4         = "10.0.0.0/16"
  from_port         = 9090
  ip_protocol       = "tcp"
  to_port           = 9090
}

resource "aws_vpc_security_group_egress_rule" "allow_all_monitoring_outcoming_traffic_ipv4" {
  security_group_id = aws_security_group.monitor_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_instance" "monitor_host" {
  ami                    = "ami-0f5568ec73c0af68f"
  instance_type          = "t3.medium"
  key_name               = aws_key_pair.bastion_key.key_name
  subnet_id              = aws_subnet.application_subnets[0].id
  vpc_security_group_ids = [aws_security_group.monitor_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.monitoring_host_role_profile.name
  user_data              = base64encode(file("./monitoring_init.sh"))
  root_block_device {
    volume_size           = 25
    volume_type           = "gp3"
    delete_on_termination = true
  }
  tags = {
    Name = "Monitoring host"
  }
}
