# 1. Definimos el proveedor (AWS) y la región
provider "aws" {
  region = "us-east-1"
}

# 2. Creamos la VPC (Tu nube privada)
resource "aws_vpc" "mi_fortaleza" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags = { Name = "VPC-Fortaleza-Segura" }
}

# 3. Internet Gateway (La puerta hacia internet para la parte pública)
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.mi_fortaleza.id
}

# 4. Subnet PÚBLICA (Aquí va el Bastion)
resource "aws_subnet" "publica" {
  vpc_id                  = aws_vpc.mi_fortaleza.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true # Asigna IP pública automático
  availability_zone       = "us-east-1a"
  tags = { Name = "Subnet-Publica-Bastion" }
}

# 5. Subnet PRIVADA (Aquí van los datos seguros)
resource "aws_subnet" "privada" {
  vpc_id            = aws_vpc.mi_fortaleza.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1a"
  tags = { Name = "Subnet-Privada-Datos" }
}

# 6. Route Table para la red pública (Salida a Internet)
resource "aws_route_table" "rt_publica" {
  vpc_id = aws_vpc.mi_fortaleza.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

# Asociamos la Route Table a la Subnet Pública
resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.publica.id
  route_table_id = aws_route_table.rt_publica.id
}

# ---------------- Seguridad ----------------

# 7. Security Group para el BASTION (Permite SSH desde cualquier lado)
resource "aws_security_group" "sg_bastion" {
  name   = "sg_bastion_allow_ssh"
  vpc_id = aws_vpc.mi_fortaleza.id

  ingress {
    description = "SSH desde Internet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # En producción, aquí pondrías solo TU IP
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # Permite salir a cualquier lado (para updates)
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# 8. Security Group para la INSTANCIA PRIVADA 
resource "aws_security_group" "sg_privado" {
  name   = "sg_privado_internal"
  vpc_id = aws_vpc.mi_fortaleza.id

  ingress {
    description     = "SSH SOLO desde el Bastion"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.sg_bastion.id] # <--- ESTO ES LA CLAVE
  }
  
  # Bloqueamos todo el tráfico de salida por seguridad (o lo abres si necesitas updates)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ---------------- INSTANCIAS (Servidores) ----------------

# 9. Servidor Bastion (En la pública)
resource "aws_instance" "bastion" {
  ami           = "ami-04b4f1a9cf54c11d0" # Ubuntu 24.04 en us-east-1 (Verificar si cambia)
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.publica.id
  key_name      = "mi-llave-linux" # <--- CAMBIA ESTO SI USAS UNA LLAVE DE AWS
  vpc_security_group_ids = [aws_security_group.sg_bastion.id]

  tags = { Name = "Servidor-Bastion" }
}

# 10. Servidor Privado (En la privada)
resource "aws_instance" "app_privada" {
  ami           = "ami-04b4f1a9cf54c11d0"
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.privada.id
  key_name      = "mi-llave-linux" # <--- CAMBIA ESTO SI USAS UNA LLAVE AWS
  vpc_security_group_ids = [aws_security_group.sg_privado.id]

  tags = { Name = "Servidor-Privado-Secreto" }
}

# OUTPUTS (Lo que nos mostrará al terminar)
output "bastion_public_ip" {
  value = aws_instance.bastion.public_ip
  description = "Usa esta IP para conectar al Bastion"
}

output "private_server_ip" {
  value = aws_instance.app_privada.private_ip
  description = "Esta IP solo es accesible DESDE el Bastion"
}
