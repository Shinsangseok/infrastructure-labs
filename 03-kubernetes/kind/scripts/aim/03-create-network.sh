#!/bin/bash

set -euo pipefail

# 네트워크 생성
podman network create \
    --subnet 172.31.0.0/24 \
    cnc-wearpoint

# 네트워크 목록 확인
podman network ls

# 네트워크 상세 확인
podman network inspect cnc-wearpoint