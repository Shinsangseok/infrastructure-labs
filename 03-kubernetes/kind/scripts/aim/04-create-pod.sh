#!/bin/bash

set -euo pipefail

# AIM Pod 생성
podman pod create \
    --name cnc-wearpoint-pod \
    --network cnc-wearpoint \
    -p 127.0.0.1:8443:443 \
    -p 127.0.0.1:5000:5000 \
    -p 127.0.0.1:3306:3306

# Pod 목록 확인
podman pod ls

# Pod 내부 컨테이너 확인
podman ps -a --pod

# Pod 상세 설정 확인
podman pod inspect cnc-wearpoint-pod

# 네트워크 상세 설정 확인
podman network inspect cnc-wearpoint