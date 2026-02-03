# AWS Secure Network Infrastructure (Terraform)

Este proyecto despliega una arquitectura de red segura en AWS utilizando **Terraform**. Implementa el patrón de diseño "Bastion Host" para segmentar la infraestructura en zonas públicas y privadas, garantizando que los servidores de datos no sean accesibles directamente desde Internet.

##  Arquitectura
El código despliega los siguientes recursos:
- **VPC Personalizada:** Una red aislada en la nube (`10.0.0.0/16`).
- **Subnet Pública:** Aloja el *Bastion Host* y tiene salida a Internet (IGW).
- **Subnet Privada:** Aloja el servidor de aplicaciones/datos, sin acceso directo desde el exterior.
- **Security Groups:** Reglas de firewall estrictas ("Defense in Depth").
  - El servidor privado SOLO acepta conexiones SSH desde el Bastion.

## 🛠 Tecnologías
- **Infrastructure as Code:** Terraform
- **Cloud Provider:** AWS (EC2, VPC, Route Tables)
- **OS:** Ubuntu 24.04 LTS

##  Cómo desplegar

### Prerrequisitos
- Terraform instalado.
- Credenciales de AWS configuradas (`aws configure`).
- Un Key Pair creado en AWS (o localmente).

### Pasos
1. **Clonar el repositorio:**
   
   git clone [https://github.com/TU_USUARIO/aws-secure-infra.git](https://github.com/TU_USUARIO/aws-secure-infra.git)
   cd aws-secure-infra

2.    Inicializar Terraform: Descarga los providers necesarios.
    

    terraform init

3.    Planificar y Aplicar: Revisa los cambios y despliega.
    

    terraform plan
    terraform apply

4.    Acceso: Terraform mostrará en el output la IP del Bastion y la IP Privada.
    

    # Conectarse al Bastion
    ssh -i "tu-llave.pem" ubuntu@IP_DEL_BASTION

    # Desde el Bastion, verificar conexión al privado
    nc -zv IP_PRIVADA 22

5.    Limpieza (Importante): Para evitar costos, destruye la infraestructura al terminar.
    

    terraform destroy

Autor: Martin Benitez
