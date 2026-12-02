// Source - https://stackoverflow.com/a/63899868
// Posted by Marcin, modified by community. See post 'Timeline' for change history
// Retrieved 2026-11-06, License - CC BY-SA 4.0

data "aws_ami" "ubuntu" {

    most_recent = true

    filter {
        name   = "name"
        values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
    }

    filter {
        name = "virtualization-type"
        values = ["hvm"]
    }

    owners = ["099720109477"]
}

output "test" {
  value = data.aws_ami.ubuntu
}


resource "aws_default_vpc" "demo-vpc" {
    tags = {
        Name = "demo-vpc"
    }
}

resource "aws_security_group" "full-access" {
    vpc_id = aws_default_vpc.demo-vpc.id

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }    

    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }    
    
    tags = {
        Name = "full-access"
    }
}

resource "aws_instance" "demo1" {
    ami = data.aws_ami.ubuntu.id
    instance_type = "t2.micro"
    vpc_security_group_ids = ["${aws_security_group.full-access.id}"]
    user_data = file("script.sh")
    associate_public_ip_address = true
}