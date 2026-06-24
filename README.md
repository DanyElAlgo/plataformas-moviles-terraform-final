# Infraestructura (Terraform) — ERP Cloud Final (Ruta B · Pilares 2 y 4)

IaC para desplegar **Purchases.API** + un **Inventory.API** mínimo en AWS con App
Runner, RDS PostgreSQL y una arquitectura serverless event-driven (EventBridge →
Lambda → S3) para los reportes PDF de órdenes de compra.

```
infra/
├─ bootstrap/            # crea el bucket S3 + tabla DynamoDB del state remoto (state local; correr 1 vez)
├─ modules/
│  ├─ network/           # VPC, subredes pub/priv (2 AZ), NAT, route tables, S3 endpoint, SGs
│  ├─ database/          # RDS PostgreSQL privada + secreto (connection string) en Secrets Manager
│  ├─ compute_ec2/       # EC2 + EIP + IAM + user_data (Docker Compose: 2 APIs + Caddy/HTTPS)
│  └─ serverless/        # EventBridge bus+rule, Lambda PDF, bucket S3 reportes, SQS DLQ, IAM
├─ envs/prod/            # composición: ECR + network + database + serverless + VPC connector + 2 servicios
├─ lambda/po_pdf/        # código de la Lambda (Python/fpdf2) + build.sh
└─ scripts/build-and-push.sh
```

## Requisitos
- AWS CLI v2 autenticado (`aws configure` con tu cuenta; credenciales **fuera** del repo).
- Terraform ≥ 1.6, Docker, Python 3, .NET SDK 10.

## Orden de despliegue (resumen — ver Runbook completo)
```bash
# 0) Secretos: nunca commitear credenciales. Las credenciales AWS van en ~/.aws/credentials.

# 1) Backend de estado remoto (una vez)
cd infra/bootstrap
terraform init && terraform apply -var state_bucket_name=<bucket-unico>
#   copia el output state_bucket_name a infra/envs/prod/backend.tf

# 2) Construir el paquete de la Lambda
bash infra/lambda/po_pdf/build.sh

# 3) Variables del entorno prod
cd infra/envs/prod
cp terraform.tfvars.example terraform.tfvars   # editar bucket_prefix y dominios
terraform init   # usa el backend S3 (editá backend.tf con tu bucket)

# 4) Crear primero los repos ECR (la EC2 hace docker pull al arrancar)
terraform apply -target=aws_ecr_repository.purchases -target=aws_ecr_repository.inventory
#    (PowerShell: encomillar cada -target, ver Runbook)

# 5) Build & push de imágenes  (PowerShell: build-and-push.ps1)
AWS_REGION=us-east-1 bash ../../scripts/build-and-push.sh

# 6) Desplegar todo
terraform apply

# 7) Crear A records hacia el output compute_public_ip:
#    erp-purchases -> <ip>, erp-inventory -> <ip>. Caddy emite los certificados solo.

# 8) Cargar el esquema en RDS (ver Runbook: túnel SSM + psql con schema.sql y seed_data.sql)
```

## Destruir (control de costos)
```bash
cd infra/envs/prod && terraform destroy
# El bucket de state (bootstrap) se conserva; destrúyelo aparte si ya no lo necesitas.
```

> **Costo:** sin NAT, los drivers son la EC2 (`t3.small`) y RDS (~$33/mes total). Apaga la
> EC2 o `terraform destroy` entre sesiones. Ver `documentation/proyecto-final/Reporte_Costos.md`.
