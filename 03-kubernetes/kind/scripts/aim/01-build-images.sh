#!/bin/bash 

set -euo pipefail 

TAG="${TAG:-v0.5}" 

# 프로젝트 루트 확인 
if [ ! -f compose.yaml ] || [ ! -f backend/Containerfile ]; then 
    echo "프로젝트 루트에서 실행하세요". 
    exit 1
fi

# ML Serving 
podman build \
    -f backend/ml/serving/Containerfile \
    -t "localhost/aim/mlflow:${TAG}" \
    backend/ml/serving 

# Backend 
podman build \
    -f backend/Containerfile \
    -t "localhost/aim/backend:${TAG}" \
    backend

# Database 
podman build \
    -f backend/db/Containerfile \
    -t "localhost/aim/database:${TAG}" \
    backend/db

# Frontend 
podman build \
    -f frontend/Containerfile \
    -t "localhost/aim/frontend:${TAG}" \
    frontend

# 이미지 확인 
podman images --filter "reference=localhost/aim/*:${TAG}"

echo "AIM 이미지 빌드 완료" 