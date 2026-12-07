packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = "~> 1"
    }
  }
}

locals {
  timestamp = regex_replace(timestamp(), "[- TZ:]", "")
}

source "amazon-ebs" "ollama_ami" {
  profile = "my_account"
  region  = "us-east-1"

  ami_name      = "ollama_ami_${local.timestamp}_v1"
  source_ami    = "ami-0332d564d76dbd8d6"
  instance_type = "t3.medium"
  ssh_username  = "ec2-user"
}

build {
  name    = "ollama_instance_build"
  sources = ["source.amazon-ebs.ollama_ami"]

  provisioner "shell" {
    inline = [
      "sudo dnf update",
      "curl -fsSL https://ollama.com/install.sh | sh",
      "ollama pull tinyllama",
      "sudo dnf install -y postgresql18",
    ]
  }
}

# source "amazon-ebs" "bastion_ami" {
#   profile = "my_account"
#   region  = "us-east-1"

#   ami_name      = "bastion_ami_${local.timestamp}_v1"
#   source_ami    = "ami-0b6d9d3d33ba97d99"
#   instance_type = "t3.micro"
#   ssh_username  = "ubuntu"
# }

# build {
#   name    = "bastion_instance_build"
#   sources = ["source.amazon-ebs.bastion_ami"]

#   provisioner "shell" {
#     inline = [
#       "sudo useradd -m jump_user -s /bin/bash",
#       "sudo mkdir /home/jump_user/.ssh",
#       "sudo chmod 700 /home/jump_user/.ssh"
#     ]
#   }

#   provisioner "file" {
#     source      = "C:/Users/bieme/.ssh/id_ed25519_task.pub"
#     destination = "/tmp/jump_user.pub"
#   }

#   provisioner "shell" {
#     inline = [
#       "sudo mv /tmp/jump_user.pub /home/jump_user/.ssh/authorized_keys",
#       "sudo chown -R jump_user:jump_user /home/jump_user/.ssh",
#       "sudo chmod 700 /home/jump_user/.ssh",
#       "sudo chmod 600 /home/jump_user/.ssh/authorized_keys",
#       "sudo printf 'Match User jump_user\n  X11Forwarding no\n  PermitTunnel no\n  GatewayPorts no\n  ForceCommand /usr/sbin/nologin\n' | sudo tee -a /etc/ssh/sshd_config",
#       "sudo systemctl restart sshd"
#     ]
#   }

# }

# source "amazon-ebs" "webui_ami" {
#   profile = "my_account"
#   region  = "us-east-1"

#   ami_name      = "webui_ami_${local.timestamp}_v1"
#   source_ami    = "ami-0332d564d76dbd8d6"
#   instance_type = "t3.medium"
#   ssh_username  = "ec2-user"
# }

# build {
#   name    = "webui_instance_build"
#   sources = ["source.amazon-ebs.webui_ami"]

#   provisioner "shell" {
#     inline = [
#       "sudo yum update -y",
#       "sudo yum install -y docker",
#       "sudo systemctl start docker",
#       "sudo systemctl enable docker"
#     ]
#   }
# }

# source "amazon-ebs" "monitoring_ami" {
#   profile = "my_account"
#   region  = "us-east-1"

#   ami_name      = "monitor_host_${local.timestamp}_v1"
#   source_ami    = "ami-0332d564d76dbd8d6"
#   instance_type = "t3.medium"
#   ssh_username  = "ec2-user"

#   launch_block_device_mappings {
#     device_name = "/dev/xvda"
#     encrypted   = true
#     volume_size = 20
#   }
# }

# build {
#   name    = "monitor_host_instance_build"
#   sources = ["source.amazon-ebs.monitoring_ami"]

#   provisioner "shell" {
#     inline = [
#       "wget -q -O gpg.key https://rpm.grafana.com/gpg.key",
#       "sudo rpm --import gpg.key",
#       "sudo printf '[grafana]\nname=grafana\nbaseurl=https://rpm.grafana.com\nrepo_gpgcheck=1\nenabled=1\ngpgcheck=1\ngpgkey=https://rpm.grafana.com/gpg.key\nsslverify=1' | sudo tee -a /etc/yum.repos.d/grafana.repo",
#       "sudo dnf install grafana -y",
#       "sudo /bin/systemctl start grafana-server.service"
#     ]
#   }

# }