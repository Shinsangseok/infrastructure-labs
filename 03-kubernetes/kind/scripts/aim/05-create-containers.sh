#!/bin/bash

set -euo pipefail

# Frontend 컨테이너 생성
podman container create \
    --pod cnc-wearpoint-pod \
    --name cnc-wearpoint-frontend \
    localhost/aim/frontend:v0.5

# Backend 컨테이너 생성
podman container create \
    --pod cnc-wearpoint-pod \
    --name cnc-wearpoint-backend \
    localhost/aim/backend:v0.5

# Serving 컨테이너 생성
podman container create \
    --pod cnc-wearpoint-pod \
    --name cnc-wearpoint-serving \
    localhost/aim/serve:v0.5

# MLflow 컨테이너 생성
podman container create \
    --pod cnc-wearpoint-pod \
    --name cnc-wearpoint-mlflow \
    localhost/aim/mlflow:v0.5

# Database 컨테이너 생성
podman container create \
    --pod cnc-wearpoint-pod \
    --name cnc-wearpoint-mysql \
    localhost/aim/database:v0.5

# Pod 및 컨테이너 생성 결과 확인
podman pod ls
podman ps -a --pod