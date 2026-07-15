# Configuracion basica de terraform
terraform {
  required_version = ">= 1.8.0"
  required_providers {
    aws={
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    
  }
}

#Configuracion de provider
provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "mi_bucket" {
  bucket = "mi-nombre-de-bucket-unico-12345-gr" 

  tags = {
    Environment = "Dev"
    Proyecto    = "MiProyecto"
  }
}
resource "aws_db_instance" "postgres_instance" {
  identifier           = "mi-base-datos-postgres"
  engine               = "postgres"
  engine_version       = "18.3" # Reemplaza con la versión deseada
  instance_class       = "db.t3.micro"
  allocated_storage    = 10
  db_name              = "midatabase"
  username             = "adminpostgres"
  password             = "PasswordSeguro123" # Es mejor usar variables o secrets
  skip_final_snapshot  = true
  publicly_accessible  = false
}

data "aws_vpc" "default" {
  default = true
}

#Grupo de seguridad con reglas de entrada SSH y HTTP
resource "aws_security_group" "web_sg" {
  name        = "terraform-web-sg"
  description = "SG para SSH y HTTP"
    vpc_id      = data.aws_vpc.default.id

}
##reglas de entrada para SSH
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.web_sg.id
  description       = "Entrada SSH"
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

##reglas de entrada para HTTP
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.web_sg.id
  description       = "Entrada HTTP"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
}

#reglas de salida

resource "aws_vpc_security_group_egress_rule" "internet" {
  security_group_id = aws_security_group.web_sg.id
  description       = "Salida a internet"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

#configuracion de la instancia EC2
resource "aws_instance" "servidor_web" {
    #declarar variables
  ami           = "ami-01edba92f9036f76e"
  instance_type = "t3.micro"
  tags = {
    Name = "Mi servidor web 2"
  }
  key_name = "claves-inst"
  associate_public_ip_address = true
  vpc_security_group_ids = [aws_security_group.web_sg.id]
}

#impresion de salidas outputs
output "instancia_id" {
  value = aws_instance.servidor_web.id
}

output "ip_publica" {
  value = aws_instance.servidor_web.public_ip
}