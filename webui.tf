resource "aws_security_group" "webui_sg" {
  name        = "webui_sg"
  description = "Security group for webui instance"
  vpc_id      = aws_vpc.main_vpc.id
  tags = {
    Name = "webui_sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_webui_bastion_ssh" {
  security_group_id = aws_security_group.webui_sg.id
  cidr_ipv4         = "10.0.1.0/24"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "allow_http_webui" {
  security_group_id = aws_security_group.webui_sg.id
  cidr_ipv4         = "10.0.0.0/16"
  from_port         = 8080
  ip_protocol       = "tcp"
  to_port           = 8080
}

resource "aws_vpc_security_group_egress_rule" "allow_all_webui_outcoming_traffic_ipv4" {
  security_group_id = aws_security_group.webui_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_instance" "webui_host" {
  ami                    = "ami-06df1978a7cc89bad"
  instance_type          = "t3.medium"
  subnet_id              = aws_subnet.application_subnets[0].id
  vpc_security_group_ids = [aws_security_group.webui_sg.id]
  key_name               = aws_key_pair.bastion_key.key_name
  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
  }
  user_data = base64encode(
    <<-EOF
                              #!/bin/bash
                              docker run -d -p 8080:8080 \
                              -e DATABASE_URL=postgresql://${aws_db_instance.postgres.username}:${urlencode(aws_db_instance.postgres.password)}@${aws_db_instance.postgres.endpoint}/openwebui \
                              -e OLLAMA_BASE_URL=http://${aws_lb.ollama_alb.dns_name}:11434  \
                              -v open-webui:/app/backend/data --name open-webui --restart always ghcr.io/open-webui/open-webui:main      
                              EOF 
  )
  tags = {
    Name = "WebUI host"
  }
  depends_on = [
    aws_autoscaling_group.app_asg
  ]

}
