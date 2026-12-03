# Despliegue Automatizado de Contenedores en AWS ECS Fargate con ALB, Auto Scaling y CI/CD mediante GitHub Actions OIDC

> Proyecto práctico de **Orquestación de Contenedores**, **Alta Disponibilidad**, **Seguridad Zero-Trust** y **CI/CD** en Amazon Web Services desarrollado por **Ronald Villacorta**.

![AWS](https://img.shields.io/badge/AWS-%23FF9900.svg?style=flat&logo=amazon-aws&logoColor=white)
![Amazon ECS](https://img.shields.io/badge/Amazon_ECS-Fargate-FF9900?style=flat&logo=amazonecs&logoColor=white)
![Amazon ECR](https://img.shields.io/badge/Amazon_ECR-Registry-FF9900?style=flat&logo=amazon-aws&logoColor=white)
![Application Load Balancer](https://img.shields.io/badge/AWS-ALB-8C4FFF?style=flat&logo=amazon-aws&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-CI%2FCD-2088FF?style=flat&logo=github-actions&logoColor=white)
![OIDC](https://img.shields.io/badge/Security-AWS_OIDC_Federation-green.svg?style=flat&logo=openid)
![Docker](https://img.shields.io/badge/Docker-Container-2496ED?style=flat&logo=docker&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-success)

---

## Descripción del Proyecto

Este proyecto implementa una arquitectura empresarial completa para el **despliegue, balanceo de carga, auto-escalado y actualización continua (CI/CD)** de aplicaciones contenerizadas en **Amazon Elastic Container Service (ECS)** utilizando **AWS Fargate** (cómputo serverless para contenedores).

A diferencia de arquitecturas tradicionales donde se administran servidores EC2 y agentes ECS manualmente, **AWS Fargate** aprovisiona y aísla cada tarea (*Task*) con su propia interfaz de red elástica (ENI), CPU, memoria y dirección IP privada dentro de **subredes privadas**, eliminando por completo la gestión de infraestructura subyacente.

### Pilares Arquitectónicos Implementados

1. **Registro Privado de Imágenes con Inmutabilidad (Amazon ECR):** Almacenamiento seguro de imágenes Docker con etiquetas inmutables para versiones (`v*`) y etiqueta mutable para `latest`.
2. **Seguridad Perimetral y Encadenamiento (*Security Group Chaining*):** Tareas ECS aisladas en subredes privadas sin IP pública, aceptando tráfico exclusivamente desde el Security Group del Application Load Balancer (ALB).
3. **Orquestación Serverless con ECS Fargate y Auto Scaling:** Servicio ECS distribuido en múltiples Zonas de Disponibilidad (Multi-AZ) con políticas de auto-escalado basadas en utilización de CPU (`Target Tracking > 50%`).
4. **Cifrado TLS y DNS Personalizado:** Terminación SSL/TLS en el ALB con certificado *Wildcard* de **ACM** y enrutamiento mediante registros **Tipo A (Alias)** en **Amazon Route 53**.
5. **Pipeline CI/CD sin Claves Estáticas (GitHub Actions + OIDC):** Construcción de imágenes Docker con `Buildx` (caché en GitHub Actions), publicación en ECR, renderizado dinámico de `task-definition.json` y despliegue *Rolling Update* en ECS Fargate mediante autenticación federada OIDC con claims inmutables.

---

## Índice

1. [Arquitectura del Proyecto](#arquitectura-del-proyecto)
2. [Fase 1: Gestión DNS, Certificado SSL (ACM) y Red VPC](#fase-1-gestión-dns-certificado-ssl-acm-y-red-vpc)
   - [1.1 Zona Alojada en Route 53 y Validación de Certificado Wildcard](#11-zona-alojada-en-route-53-y-validación-de-certificado-wildcard)
   - [1.2 Registro Tipo A (Alias) hacia el Application Load Balancer](#12-registro-tipo-a-alias-hacia-el-application-load-balancer)
3. [Fase 2: Registro de Contenedores (ECR) y Seguridad Perimetral](#fase-2-registro-de-contenedores-ecr-y-seguridad-perimetral)
   - [2.1 Creación del Repositorio Privado en Amazon ECR](#21-creación-del-repositorio-privado-en-amazon-ecr)
   - [2.2 Security Group del Application Load Balancer](#22-security-group-del-application-load-balancer)
   - [2.3 Security Group de las Tareas ECS (Security Group Chaining)](#23-security-group-de-las-tareas-ecs-security-group-chaining)
4. [Fase 3: Clúster ECS y Definición de Tareas (Task Definition)](#fase-3-clúster-ecs-y-definición-de-tareas-task-definition)
   - [3.1 Creación del Clúster ECS con Capacidad Fargate](#31-creación-del-clúster-ecs-con-capacidad-fargate)
   - [3.2 Task Definition: Infraestructura, CPU/Memoria y Roles IAM](#32-task-definition-infraestructura-cpumemoria-y-roles-iam)
   - [3.3 Configuración del Contenedor y Mapeo de Puertos](#33-configuración-del-contenedor-y-mapeo-de-puertos)
   - [3.4 Variables de Entorno y Gestión de Secretos](#34-variables-de-entorno-y-gestión-de-secretos)
   - [3.5 Centralización de Logs en Amazon CloudWatch](#35-centralización-de-logs-en-amazon-cloudwatch)
   - [3.6 Health Checks a Nivel de Contenedor vs. ALB](#36-health-checks-a-nivel-de-contenedor-vs-alb)
   - [3.7 Almacenamiento Efímero de la Tarea](#37-almacenamiento-efímero-de-la-tarea)
5. [Fase 4: Servicio ECS, Balanceo de Carga y Auto Scaling](#fase-4-servicio-ecs-balanceo-de-carga-y-auto-scaling)
   - [4.1 Creación del Servicio ECS y Estrategia de Capacidad](#41-creación-del-servicio-ecs-y-estrategia-de-capacidad)
   - [4.2 Configuración de Despliegue y Réplicas](#42-configuración-de-despliegue-y-réplicas)
   - [4.3 Networking Privado (Sin IP Pública)](#43-networking-privado-sin-ip-pública)
   - [4.4 Service Discovery (Comunicación entre Microservicios)](#44-service-discovery-comunicación-entre-microservicios)
   - [4.5 Integración con Application Load Balancer y Target Group](#45-integración-con-application-load-balancer-y-target-group)
   - [4.6 Auto Scaling del Servicio (Política de CPU > 50%)](#46-auto-scaling-del-servicio-política-de-cpu--50)
   - [4.7 Verificación de Tareas Activas, Logs y Balanceo de IPs](#47-verificación-de-tareas-activas-logs-y-balanceo-de-ips)
6. [Fase 5: Autenticación Federada OIDC y Permisos IAM de Mínimo Privilegio](#fase-5-autenticación-federada-oidc-y-permisos-iam-de-mínimo-privilegio)
   - [5.1 Por qué OIDC en lugar de Credenciales Estáticas](#51-por-qué-oidc-en-lugar-de-credenciales-estáticas)
   - [5.2 Creación del Rol IAM y Política de Mínimo Privilegio (ECR + ECS + PassRole)](#52-creación-del-rol-iam-y-política-de-mínimo-privilegio-ecr--ecs--passrole)
   - [5.3 Trust Policy con Claims Inmutables (`user_id` y `repository_id`)](#53-trust-policy-con-claims-inmutables-user_id-y-repository_id)
7. [Fase 6: Pipeline CI/CD Automatizado con GitHub Actions](#fase-6-pipeline-cicd-automatizado-con-github-actions)
   - [6.1 Construcción Incremental del Workflow (`hello-ronald.yml`)](#61-construcción-incremental-del-workflow-hello-ronaldyml)
   - [6.2 Renderizado Dinámico de `task-definition.json`](#62-renderizado-dinámico-de-task-definitionjson)
   - [6.3 Ejecución Exitosa del Pipeline y Despliegue Rolling Update](#63-ejecución-exitosa-del-pipeline-y-despliegue-rolling-update)
8. [Fundamentos Técnicos y Conceptos Clave](#fundamentos-técnicos-y-conceptos-clave)
9. [Decisiones Técnicas Relevantes](#decisiones-técnicas-relevantes)
10. [Posibles Mejoras y Roadmap hacia Producción](#posibles-mejoras-y-roadmap-hacia-producción)
11. [Referencias Oficiales](#referencias-oficiales)

---

## Arquitectura del Proyecto

El siguiente diagrama ilustra la arquitectura completa en AWS (VPC Multi-AZ, Route 53, ACM, ALB, ECS Fargate en subredes privadas, ECR y CloudWatch) integrada con el pipeline CI/CD de GitHub Actions mediante OIDC:

![Arquitectura AWS y Pipeline CI/CD con ECS Fargate](./Arquitectura%20AWS%20y%20Pipeline%20CI_CD%20con%20ECS%20Fargate.png)

```mermaid
flowchart TD
    Dev(["Desarrollador"]) -->|"git push (main)"| GH["Repositorio GitHub<br>(App Nginx + Dockerfile)"]

    subgraph CICD["GitHub Actions (CI/CD Runner)"]
        Build["Docker Buildx + Cache<br>Build & Push"]
        OIDC["Token JWT OIDC<br>(id-token: write)"]
        Render["Render Task Definition<br>& Deploy ECS"]
    end

    subgraph IAM["AWS IAM (Zero Static Keys)"]
        Provider["OIDC Identity Provider"]
        Role["IAM Role: github-actions-role<br>• ECR Push + ECS Deploy + iam:PassRole"]
    end

    subgraph AWSInfra["VPC Multi-AZ (Subredes Públicas y Privadas)"]
        ECR["Amazon ECR<br>(Registro Privado Docker)"]
        ALB["Application Load Balancer (Público)<br>• Listener 80 ➔ 443 (ACM SSL)<br>• Target Group (Tipo IP)"]
        subgraph ECSCluster["Amazon ECS Cluster (Fargate)"]
            Task1["ECS Task 1 (Privada)<br>Contenedor: app (Nginx)"]
            Task2["ECS Task 2 (Privada)<br>Contenedor: app (Nginx)"]
        end
        CW["Amazon CloudWatch Logs"]
    end

    R53["Amazon Route 53<br>(Registro A Alias)"] --> ALB
    Client(["Usuarios Finales"]) <-->|"HTTPS (443)"| R53

    GH --> Build
    OIDC -->|"AssumeRoleWithWebIdentity"| Provider --> Role
    Build -->|"Push Imagen :vN"| ECR
    Render -->|"Nueva Revisión TD"| ECSCluster
    ALB -->|"Puerto 80 (SG Chaining)"| Task1 & Task2
    Task1 & Task2 -.->|"Pull Imagen"| ECR
    Task1 & Task2 -.->|"Logs"| CW
```

---

## Fase 1: Gestión DNS, Certificado SSL (ACM) y Red VPC

### 1.1 Zona Alojada en Route 53 y Validación de Certificado Wildcard

Partiendo de una **VPC Multi-AZ** con subredes públicas (para el ALB) y subredes privadas (para las tareas de ECS Fargate), se configuró la zona alojada en **Amazon Route 53** y se emitió un certificado SSL/TLS *Wildcard* en **AWS Certificate Manager (ACM)** validado automáticamente mediante registros `CNAME` en Route 53.

![Zona alojada en Route 53](imagenes/route53_dominio.png)

![Validación DNS del certificado en espera](imagenes/wait_validate_certified.png)

![Certificado SSL emitido en estado Issued](imagenes/validate_certified.png)

> **Nota:** El registro `CNAME` creado por ACM en Route 53 debe mantenerse intacto para permitir la renovación automática del certificado sin intervención manual.

![Registro CNAME persistente en Route 53](imagenes/register_acm.png)

### 1.2 Registro Tipo A (Alias) hacia el Application Load Balancer

Para apuntar el dominio raíz (*Zone Apex*) hacia el balanceador sin infringir el estándar RFC 1034 (que prohíbe CNAMEs en la raíz), se utilizó un **Registro Tipo A con funcionalidad Alias** en Route 53.

![Registro Tipo A Alias apuntando al balanceador](imagenes/route53_to_cloudfront.png)

---

## Fase 2: Registro de Contenedores (ECR) y Seguridad Perimetral

### 2.1 Creación del Repositorio Privado en Amazon ECR

Se creó un repositorio privado en **Amazon Elastic Container Registry (ECR)** para almacenar las imágenes Docker de la aplicación.
* **Buena Práctica de Inmutabilidad:** Se recomienda configurar la mutabilidad de etiquetas en *Mutable* para `latest`, pero aplicar filtros de inmutabilidad para etiquetas de versión (`v*`), evitando que una versión ya desplegada pueda ser sobrescrita accidentalmente.

![Creación del repositorio privado en Amazon ECR](imagenes/ecr-created.png)

### 2.2 Security Group del Application Load Balancer

Se creó un Security Group dedicado para el ALB (`alb-sg`) habilitando tráfico entrante por los puertos `80` (HTTP) y `443` (HTTPS) desde internet (`0.0.0.0/0`), y restringiendo la salida hacia las subredes privadas donde operan las tareas de ECS.

![Configuración del Security Group del ALB](imagenes/alb-sg.png)

### 2.3 Security Group de las Tareas ECS (Security Group Chaining)

Para las tareas en ECS Fargate (`ecs-sg`), se aplicó el patrón **Security Group Chaining**:
* **Inbound:** Puerto `80` permitiendo tráfico **exclusivamente cuyo origen sea el Security Group del ALB**. Ningún cliente externo puede conectarse directamente a los contenedores.
* **Outbound:** Salida a internet (a través de NAT Gateway / VPC Endpoints) necesaria para descargar imágenes desde ECR, resolver dependencias y enviar registros hacia CloudWatch Logs.

![Configuración del Security Group de las tareas ECS](imagenes/ecs-sg.png)

---

## Fase 3: Clúster ECS y Definición de Tareas (Task Definition)

### 3.1 Creación del Clúster ECS con Capacidad Fargate

Un **Clúster de ECS** es una agrupación lógica de servicios y tareas. Se configuró utilizando exclusivamente **AWS Fargate** como proveedor de capacidad (*serverless*), lo que elimina la necesidad de administrar instancias EC2 subyacentes.

> **Concepto clave — Namespaces y Service Connect:** Al crear un clúster, AWS ofrece configurar un *Namespace* para *Service Connect* / *Service Discovery*. Esto permite que múltiples microservicios dentro del mismo clúster se comuniquen entre sí usando nombres DNS internos amigables (por ejemplo `http://api-pagos:8080`) sin pasar por un balanceador externo.

![Configuración del Clúster ECS con AWS Fargate](imagenes/cluster_configuration.png)

### 3.2 Task Definition: Infraestructura, CPU/Memoria y Roles IAM

La **Task Definition** es la plantilla JSON que describe cómo se ejecutará el contenedor. En ella se definen los recursos proporcionales de **CPU y Memoria** (por ejemplo, `0.5 vCPU` y `1 GB RAM`, orientados a microservicios livianos) y dos roles IAM fundamentales:
* **Task Execution Role (`ecsTaskExecutionRole`):** Obligatorio. Otorga permisos al agente de ECS **antes** de iniciar el contenedor para descargar la imagen desde ECR, leer secretos de SSM/Secrets Manager y enviar logs a CloudWatch.
* **Task Role:** Opcional. Otorga permisos a la aplicación **durante** su ejecución para interactuar con otros servicios de AWS (por ejemplo, leer un bucket S3 o escribir en DynamoDB).

![Requisitos de infraestructura y roles IAM en la Task Definition](imagenes/infraestructure_requirement_taskDefinition.png)

### 3.3 Configuración del Contenedor y Mapeo de Puertos

Se definió el contenedor principal llamado `app`, especificando la imagen base inicial y el mapeo de puertos (`80:80`) para exponer el servidor web Nginx hacia el Target Group del balanceador.

![Configuración del contenedor y puertos en la Task Definition](imagenes/container_taskDefinition.png)

### 3.4 Variables de Entorno y Gestión de Secretos

La sección de entorno permite inyectar variables en texto plano o referencias seguras mediante `valueFrom` hacia **AWS Systems Manager (SSM) Parameter Store** (muy utilizado por su simplicidad y bajo costo) o **AWS Secrets Manager** (orientado a credenciales con rotación automática).

![Variables de entorno en la Task Definition](imagenes/enviroments_taskDefinition.png)

### 3.5 Centralización de Logs en Amazon CloudWatch

Se habilitó el driver `awslogs` para que toda la salida estándar (`stdout` / `stderr`) del contenedor se envíe automáticamente a un *Log Group* dedicado en **Amazon CloudWatch Logs**, facilitando la auditoría y el troubleshooting sin necesidad de ingresar al contenedor.

![Configuración de logs hacia CloudWatch en la Task Definition](imagenes/logs_taskDefinition.png)

### 3.6 Health Checks a Nivel de Contenedor vs. ALB

Aunque la Task Definition permite configurar comandos de verificación interna (como `curl -f http://localhost/health || exit 1`), si la imagen base no incluye `curl` o si ya existe un **Application Load Balancer** realizando sondeos HTTP de Capa 7, es una buena práctica omitir el Health Check interno del contenedor para evitar falsos negativos y reinicios innecesarios.

![Configuración de Health Checks en la Task Definition](imagenes/health_taskDefinition.png)

### 3.7 Almacenamiento Efímero de la Tarea

Por defecto, AWS Fargate asigna `21 GiB` de almacenamiento efímero para el sistema de archivos del contenedor, suficiente para la ejecución de aplicaciones web sin estado (*stateless*).

![Configuración de almacenamiento efímero en la Task Definition](imagenes/storage_taskDefinition.png)

---

## Fase 4: Servicio ECS, Balanceo de Carga y Auto Scaling

### 4.1 Creación del Servicio ECS y Estrategia de Capacidad

El **Servicio ECS** se encarga de mantener el número deseado de tareas activas, reemplazarlas si fallan y conectarlas al balanceador. Se seleccionó la Task Definition creada y la estrategia de capacidad sobre **Fargate**.

![Selección de Task Definition y nombre del Servicio ECS](imagenes/service_name.png)

![Estrategia de proveedor de capacidad Fargate en el Servicio](imagenes/environment_svc.png)

### 4.2 Configuración de Despliegue y Réplicas

Se configuró el despliegue con **2 réplicas deseadas** (*Desired Tasks*) distribuidas en múltiples Zonas de Disponibilidad para garantizar alta disponibilidad, junto con un periodo de gracia de *Health Check* de `30 segundos`.

![Configuración de réplicas y despliegue en el Servicio ECS](imagenes/deployment.configure_svc.png)

### 4.3 Networking Privado (Sin IP Pública)

Siguiendo el principio de menor privilegio, las tareas se desplegaron en **subredes privadas** deshabilitando la asignación de IP pública (*Public IP: Turned off*) y asociando el Security Group `ecs-sg`.

![Configuración de red privada para las tareas del Servicio ECS](imagenes/networking_svc.png)

### 4.4 Service Discovery (Comunicación entre Microservicios)

La opción de *Service Discovery* se deja deshabilitada en arquitecturas de un único servicio expuesto vía ALB, reservándose para escenarios donde múltiples microservicios privados necesitan descubrirse internamente por DNS.

![Configuración de Service Discovery en el Servicio ECS](imagenes/service_discovery_svc.png)

### 4.5 Integración con Application Load Balancer y Target Group

Se vinculó el Servicio ECS al **Application Load Balancer** existente mediante el listener HTTPS (`443`) y un **Target Group de tipo IP** (`ecs-tg`).

![Integración del Servicio ECS con el Application Load Balancer](imagenes/load_balancing_svc.png)

#### Listeners y Reglas del Application Load Balancer
En el ALB se configuran dos listeners para garantizar cifrado obligatorio y enrutamiento limpio:
* **Listener HTTP (Puerto 80):** Redirige automáticamente todo el tráfico entrante hacia **HTTPS (443)** mediante una redirección permanente `HTTP 301`.
* **Listener HTTPS (Puerto 443):** Evalúa la regla basada en host (*Host Header*) para nuestro dominio en Route 53 y, con **prioridad 100**, reenvía el tráfico hacia el Target Group `ecs-tg` (dejando espacio en prioridades inferiores para futuras rutas o microservicios).

![Reglas de listener 80 y 443 en el Application Load Balancer](imagenes/alb-rules.png)

#### Target Group de Tipo IP (`ecs-tg`)
A diferencia de EC2 tradicional (donde el Target Group apunta a IDs de instancias), en **AWS Fargate** cada tarea recibe su propia interfaz de red elástica (ENI) e IP privada. Por ello, `ecs-tg` se configura con **Target Type: IP** escuchando en el puerto `80` (HTTP interno detrás del ALB) y ejecutando *Health Checks* periódicos para asegurar que solo las tareas saludables reciban tráfico.

![Target Group de tipo IP registrando las tareas de Fargate](imagenes/ecs-tg.png)

### 4.6 Auto Scaling del Servicio (Política de CPU > 50%)

Se habilitó **Service Auto Scaling** con un mínimo de `1` tarea y un máximo de `4` tareas, definiendo una política de seguimiento de objetivo (*Target Tracking*) para escalar automáticamente cuando el promedio de uso de **CPU supere el 50%**.

![Configuración de Auto Scaling en el Servicio ECS](imagenes/service_autoscaling_svc.png)

### 4.7 Verificación de Tareas Activas, Logs y Balanceo de IPs

Una vez aprovisionado el servicio, se observa que las 2 tareas pasan a estado `RUNNING`, cada una con su propia configuración de red e IP privada dentro de las subredes privadas.

![Tareas en ejecución dentro del Servicio ECS](imagenes/tasks_running.png)

![Detalle de configuración y red de una tarea activa](imagenes/configuration_task.png)

Desde la pestaña de logs de la tarea se confirman las trazas enviadas en tiempo real hacia CloudWatch Logs.

![Logs del contenedor app centralizados en CloudWatch](imagenes/logs_task_ecs.png)

Al acceder al dominio mediante HTTPS y recargar la página, se comprueba cómo el ALB distribuye el tráfico entre las distintas réplicas, reflejando el cambio de IP privada de cada tarea Fargate.

![Respuesta servida desde la Tarea 1](imagenes/app_ip1.png)

![Respuesta servida desde la Tarea 2](imagenes/app_ip2.png)

---

## Fase 5: Autenticación Federada OIDC y Permisos IAM de Mínimo Privilegio

### 5.1 Por qué OIDC en lugar de Credenciales Estáticas

Para automatizar los despliegues desde **GitHub Actions** hacia ECR y ECS sin almacenar claves estáticas (`AWS_ACCESS_KEY_ID`) en el repositorio, se implementó **OpenID Connect (OIDC)**:
* GitHub emite un token JWT efímero por cada ejecución del workflow.
* AWS IAM valida el token contra el proveedor OIDC (`token.actions.githubusercontent.com`) y otorga credenciales temporales mediante `sts:AssumeRoleWithWebIdentity`.

### 5.2 Creación del Rol IAM y Política de Mínimo Privilegio (ECR + ECS + PassRole)

Se creó el rol `github-actions-role` aplicando el principio de **mínimo privilegio**, otorgando únicamente los permisos necesarios para:
* **ECR:** Autenticarse y subir capas de imágenes Docker.
* **ECS:** Registrar nuevas revisiones de Task Definition y actualizar el servicio.
* **IAM (`iam:PassRole`):** Autorizar al pipeline a entregar el rol `ecsTaskExecutionRole` al servicio `ecs-tasks.amazonaws.com` para que Fargate pueda descargar imágenes y escribir logs.

![Creación del rol IAM para GitHub Actions](imagenes/role_github.png)

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "ECRLoginAndPush",
            "Effect": "Allow",
            "Action": [
                "ecr:GetAuthorizationToken",
                "ecr:BatchCheckLayerAvailability",
                "ecr:GetDownloadUrlForLayer",
                "ecr:BatchGetImage",
                "ecr:PutImage",
                "ecr:InitiateLayerUpload",
                "ecr:UploadLayerPart",
                "ecr:CompleteLayerUpload"
            ],
            "Resource": "*"
        },
        {
            "Sid": "ECSDeploy",
            "Effect": "Allow",
            "Action": [
                "ecs:RegisterTaskDefinition",
                "ecs:DescribeTaskDefinition",
                "ecs:UpdateService",
                "ecs:DescribeServices"
            ],
            "Resource": "*"
        },
        {
            "Sid": "PassRoleToECS",
            "Effect": "Allow",
            "Action": "iam:PassRole",
            "Resource": "arn:aws:iam::061206535407:role/ecsTaskExecutionRole",
            "Condition": {
                "StringEquals": {
                    "iam:PassedToService": "ecs-tasks.amazonaws.com"
                }
            }
        }
    ]
}
```

![Política de mínimo privilegio aplicada al rol de GitHub Actions](imagenes/minimo_privilegio_ecs.png)

### 5.3 Trust Policy con Claims Inmutables (`user_id` y `repository_id`)

Siguiendo el estándar de seguridad de GitHub (vigente desde julio de 2026) para prevenir ataques de *repo squatting*, la *Trust Policy* valida el claim `aud` (`sts.amazonaws.com`) y el claim `sub` utilizando los identificadores numéricos inmutables de usuario (`132775200`) y repositorio (`1481804582`).

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Principal": {
                "Federated": "arn:aws:iam::061206535407:oidc-provider/token.actions.githubusercontent.com"
            },
            "Action": "sts:AssumeRoleWithWebIdentity",
            "Condition": {
                "StringEquals": {
                    "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
                },
                "StringLike": {
                    "token.actions.githubusercontent.com:sub": [
                        "repo:RonaldVillacorta@132775200/aws-ecs-fargate-alb-autoscaling@1481804582:ref:refs/heads/main",
                        "repo:RonaldVillacorta@132775200/aws-ecs-fargate-alb-autoscaling@1481804582:ref:refs/heads/main"
                    ]
                }
            }
        }
    ]
}
```

![Trust Policy del rol IAM con claims inmutables](imagenes/trust_policy_ecs.png)

---

## Fase 6: Pipeline CI/CD Automatizado con GitHub Actions

El pipeline `.github/workflows/hello-ronald.yml` automatiza todo el ciclo de entrega ante cada `push` en `main`. A continuación se detalla cada bloque del workflow paso a paso:

### 6.1 Disparador, Permisos OIDC y Preparación del Runner

Se define el disparador en la rama `main` y se declaran los permisos mínimos del `GITHUB_TOKEN`: `id-token: write` (indispensable para solicitar el token JWT OIDC a GitHub) y `contents: read` (para clonar el repositorio). Luego se clona el código y se habilita **Docker Buildx** (BuildKit) para compilaciones más rápidas con caché.

```yaml
name: Deploy to Ronald with ECR + ECS + Fargate + GitHub Actions
run-name: Deploy for ${{ github.ref_name }}

on:
  push:
    branches:
      - main

permissions:
  id-token: write
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v7

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v4
```

### 6.2 Autenticación Federada en AWS y Login en Amazon ECR

El runner intercambia su token JWT OIDC por credenciales temporales de AWS asumiendo `github-actions-role` (sin claves estáticas) e inicia sesión en el registro privado de **Amazon ECR**.

```yaml
      - name: Configure AWS credentials
        uses: aws-actions/configure-aws-credentials@v6
        with:
          role-to-assume: arn:aws:iam::061206535407:role/github-actions-role
          aws-region: us-east-1

      - name: Login to ECR
        uses: docker/login-action@v4
        with:
          registry: 061206535407.dkr.ecr.us-east-1.amazonaws.com
```

### 6.3 Build y Push de la Imagen Docker a ECR

Se construye la imagen a partir del `Dockerfile` y se publica en ECR etiquetada con el número de ejecución (`v${{ github.run_number }}`), aprovechando la caché nativa de GitHub Actions (`type=gha`) para acelerar futuros despliegues.

```yaml
      - name: Build and push image
        uses: docker/build-push-action@v7
        with:
          push: true
          tags: 061206535407.dkr.ecr.us-east-1.amazonaws.com/ecr-hello-word:v${{ github.run_number }}
          cache-from: type=gha
          cache-to: type=gha,mode=max
```

### 6.4 Renderizado Dinámico de `task-definition.json` y Despliegue en ECS

El archivo `task-definition.json` reside en el repositorio de la aplicación. La acción `amazon-ecs-render-task-definition@v1` inyecta dinámicamente la nueva etiqueta de imagen ECR en el contenedor `app` sin modificar infraestructura en Terraform. Finalmente, `amazon-ecs-deploy-task-definition@v2` registra la nueva revisión y actualiza el servicio `svc-hello-word-ecs` esperando estabilidad (`wait-for-service-stability: true`).

```yaml
      - name: Render Amazon ECS task definition
        id: render-web-container
        uses: aws-actions/amazon-ecs-render-task-definition@v1
        with:
          task-definition: task-definition.json
          container-name: app
          image: 061206535407.dkr.ecr.us-east-1.amazonaws.com/ecr-hello-word:v${{ github.run_number }}

      - name: Deploy to Amazon ECS service
        uses: aws-actions/amazon-ecs-deploy-task-definition@v2
        with:
          task-definition: ${{ steps.render-web-container.outputs.task-definition }}
          service: svc-hello-word-ecs
          cluster: cluster-svc-ecs
          wait-for-service-stability: true
```

![Renderizado de Task Definition en el pipeline](imagenes/render_taskDefinition.png)

### 6.5 Workflow Completo (`.github/workflows/hello-ronald.yml`)

```yaml
name: Deploy to Ronald with ECR + ECS + Fargate + GitHub Actions
run-name: Deploy for ${{ github.ref_name }}

on:
  push:
    branches:
      - main

permissions:
  id-token: write
  contents: read

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - name: Checkout code
        uses: actions/checkout@v7

      - name: Set up Docker Buildx
        uses: docker/setup-buildx-action@v4

      - name: Configure AWS credentials
        uses: aws-actions/configure-aws-credentials@v6
        with:
          role-to-assume: arn:aws:iam::061206535407:role/github-actions-role
          aws-region: us-east-1

      - name: Login to ECR
        uses: docker/login-action@v4
        with:
          registry: 061206535407.dkr.ecr.us-east-1.amazonaws.com

      - name: Build and push image
        uses: docker/build-push-action@v7
        with:
          push: true
          tags: 061206535407.dkr.ecr.us-east-1.amazonaws.com/ecr-hello-word:v${{ github.run_number }}
          cache-from: type=gha
          cache-to: type=gha,mode=max

      - name: Render Amazon ECS task definition
        id: render-web-container
        uses: aws-actions/amazon-ecs-render-task-definition@v1
        with:
          task-definition: task-definition.json
          container-name: app
          image: 061206535407.dkr.ecr.us-east-1.amazonaws.com/ecr-hello-word:v${{ github.run_number }}

      - name: Deploy to Amazon ECS service
        uses: aws-actions/amazon-ecs-deploy-task-definition@v2
        with:
          task-definition: ${{ steps.render-web-container.outputs.task-definition }}
          service: svc-hello-word-ecs
          cluster: cluster-svc-ecs
          wait-for-service-stability: true
```

### 6.6 Ejecución Exitosa del Pipeline y Despliegue Rolling Update

Al realizar un `push` en `main`, GitHub Actions ejecuta el pipeline completo, sube la nueva imagen a ECR y lanza un despliegue **Rolling Update** en ECS Fargate: primero levanta las nuevas tareas saludables y, una vez verificadas por el ALB, drena y termina las tareas de la versión anterior sin tiempo de inactividad (*Zero Downtime*).

![Ejecución exitosa del pipeline CI/CD en GitHub Actions](imagenes/cicd_ecs.png)

![Nueva revisión de tareas desplegándose en el Servicio ECS](imagenes/service_newTasks.png)

![Aplicación web actualizada automáticamente tras el despliegue CI/CD](imagenes/web_update_ecs.png)

---

## Fundamentos Técnicos y Conceptos Clave

### 1. Jerarquía en Amazon ECS
`Clúster` (agrupación lógica) ➔ `Service` (gestiona réplicas, auto-scaling y ALB) ➔ `Task` (unidad mínima de ejecución, equivalente a un Pod en Kubernetes) ➔ `Container` (proceso aislado). Como buena práctica, cada Task debe contener **un único contenedor principal** (y opcionalmente un *sidecar* de monitoreo/logs), evitando acoplar aplicación y base de datos en la misma Task.

### 2. Task Execution Role vs. Task Role
* **Task Execution Role:** Permisos para el plano de control de ECS **antes** de que arranque tu app (descargar imagen de ECR, obtener parámetros de SSM, enviar logs a CloudWatch).
* **Task Role:** Permisos para el código de tu aplicación **durante** su ejecución (acceder a S3, DynamoDB, SQS, etc.).

### 3. SSM Parameter Store vs. AWS Secrets Manager
* **SSM Parameter Store:** Ideal para configuración e incluso secretos cifrados con KMS (*SecureString*); muy económico y de integración directa con ECS.
* **Secrets Manager:** Orientado a credenciales críticas que requieren **rotación automática** nativa (por ejemplo, contraseñas de RDS).

### 4. Estrategias de Despliegue en ECS
* **Rolling Update:** Crea tareas de la nueva versión y, cuando pasan el Health Check, elimina las anteriores (usada en este proyecto).
* **Blue/Green:** Levanta un grupo paralelo idéntico y realiza el cambio de tráfico en el ALB.
* **Canary / Linear:** Envía un porcentaje pequeño y gradual de tráfico (`5%`, `10%`) hacia la nueva versión antes de completar el cambio.

---

## Decisiones Técnicas Relevantes

| Decisión Técnica | Justificación y Beneficio |
|---|---|
| **AWS Fargate vs. ECS sobre EC2** | Elimina la administración, parcheo y escalado de instancias EC2 y agentes ECS; cada tarea cuenta con aislamiento de red y ENI propia. |
| **Tareas en Subredes Privadas** | Reduce a cero la exposición directa a internet; el tráfico ingresa únicamente vía ALB mediante *Security Group Chaining*. |
| **Task Definition fuera de Terraform** | Separar el ciclo de vida de la app (`task-definition.json` en el repo) del ciclo de vida de la infraestructura evita ejecutar `terraform apply` en cada cambio de código. |
| **Federación OIDC + Claims Inmutables** | Elimina claves estáticas de AWS en GitHub y previene ataques de *repo squatting* mediante IDs numéricos. |
| **Permisos IAM Granulares + `iam:PassRole`** | Restringe al pipeline exclusivamente a ECR, ECS y a pasar `ecsTaskExecutionRole` al servicio `ecs-tasks.amazonaws.com`. |
| **Docker Buildx con Caché GHA** | Acelera los tiempos de compilación en el runner reutilizando capas cacheadas en GitHub Actions. |

---

## Posibles Mejoras y Roadmap hacia Producción

1. **Despliegues Blue/Green con AWS CodeDeploy:** Implementar validación previa en un Target Group de pruebas antes de conmutar el 100% del tráfico productivo.
2. **Escaneo de Vulnerabilidades en ECR:** Habilitar *Amazon Inspector* / *ECR Image Scanning* para detectar CVEs en las imágenes Docker antes de desplegarlas en Fargate.
3. **Almacenamiento Compartido con Amazon EFS:** Montar volúmenes EFS en las tareas en caso de requerir persistencia compartida o acceso centralizado a logs de Nginx.
4. **Ambientes Separados (`develop` / `production`):** Incorporar *GitHub Environments* con aprobaciones manuales requeridas antes de desplegar a producción.

---

## Referencias Oficiales

- [AWS Documentation — Amazon ECS Developer Guide](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/Welcome.html)
- [AWS Documentation — Amazon ECS Task Execution IAM Role](https://docs.aws.amazon.com/AmazonECS/latest/developerguide/task_execution_IAM_role.html)
- [GitHub Actions — Amazon ECS Render Task Definition](https://github.com/aws-actions/amazon-ecs-render-task-definition)
- [GitHub Actions — Amazon ECS Deploy Task Definition](https://github.com/aws-actions/amazon-ecs-deploy-task-definition)
- [GitHub Docs — Configuring OpenID Connect in Amazon Web Services](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/configuring-openid-connect-in-amazon-web-services)
