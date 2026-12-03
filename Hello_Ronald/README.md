# Hello Ronald - Docker Base Image

Imagen base ligera y elegante con Nginx sobre Alpine Linux.

## 🚀 Uso Rápido

### 1. Construir la imagen
Reemplazá `<tu-usuario>` por tu usuario de Docker Hub:

```bash
docker build -t <tu-usuario>/hello-ronald:latest .
```

### 2. Probar localmente
```bash
docker run -d --name hello-ronald -p 8080:80 <tu-usuario>/hello-ronald:latest
```
Abrí tu navegador en: [http://localhost:8080](http://localhost:8080)

### 3. Subir a Docker Hub
```bash
docker login
docker push <tu-usuario>/hello-ronald:latest
```

### 4. Limpieza
```bash
docker stop hello-ronald && docker rm hello-ronald
```
