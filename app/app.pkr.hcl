packer {
  required_plugins {
    amazon = {
      version = ">= 1.8.1"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

data "amazon-ami" "ubuntu" {
  filters = {
    name                = "ubuntu/images/hvm-ssd*/ubuntu-resolute-26.04-amd64-server-*"
    root-device-type    = "ebs"
    virtualization-type = "hvm"
  }

  most_recent = true
  owners      = ["099720109477"]
  region      = "eu-central-1"
  profile     = "personal-mgmt-admin"
}

source "amazon-ebs" "ubuntu" {
  ami_name        = "vervium-cloud-ai-${uuidv4()}"
  ami_description = "Vervium Cloud AI on Ubuntu with CloudWatch Agent"
  instance_type   = "t3.micro"
  region          = "eu-central-1"
  profile         = "personal-mgmt-admin"
  source_ami      = data.amazon-ami.ubuntu.id
  ssh_username    = "ubuntu"
}

build {
  sources = ["source.amazon-ebs.ubuntu"]

  # Copy the application directory
  provisioner "file" {
    source      = "../app"
    destination = "/tmp/"
  }

  # Upload CloudWatch Agent configuration
  provisioner "file" {
    source      = "amazon-cloudwatch-agent.json"
    destination = "/tmp/amazon-cloudwatch-agent.json"
  }

  # Upload Supervisor configuration
  provisioner "file" {
    source      = "cloudwatch-agent.conf"
    destination = "/tmp/cloudwatch-agent.conf"
  }

  provisioner "shell" {
    inline = [
      # Create application user
      "sudo useradd -m -s /bin/bash app-user",

      # Move application files
      "sudo mv /tmp/app /home/app-user",
      "sudo chown -R app-user:app-user /home/app-user/app",

      # Install application dependencies
      "sudo -u app-user -H bash /home/app-user/app/install-dependencies.sh",

      # Configure application service
      "sudo mv /home/app-user/app/vervium-cloud-ai.service /etc/systemd/system/",
      "sudo systemctl daemon-reload",
      "sudo systemctl enable vervium-cloud-ai",

      # Install Supervisor and wget
      "sudo apt-get update",
      "sudo apt-get install -y supervisor wget",

      # Download CloudWatch Agent
      "wget -q https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb -O /tmp/amazon-cloudwatch-agent.deb",

      # Install CloudWatch Agent
      "sudo dpkg -i /tmp/amazon-cloudwatch-agent.deb",

      # Copy agent configuration
      "sudo cp /tmp/amazon-cloudwatch-agent.json /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json",

      # Generate runtime configuration
      "sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json",

      # Install Supervisor configuration
      "sudo cp /tmp/cloudwatch-agent.conf /etc/supervisor/conf.d/cloudwatch-agent.conf",

      # Let Supervisor manage the agent instead of systemd
      "sudo systemctl disable --now amazon-cloudwatch-agent || true",

      # Enable Supervisor
      "sudo systemctl enable supervisor",
      "sudo systemctl start supervisor",
      "sudo supervisorctl reread",
      "sudo supervisorctl update",

      # Stop agent before AMI creation
      "sudo supervisorctl stop cloudwatch-agent || true"
    ]
  }
}