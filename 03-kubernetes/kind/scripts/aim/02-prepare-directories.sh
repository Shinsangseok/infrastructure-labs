#!/bin/bash 

set -euo pipefail

if [ ! -d compose.yaml]; then 
    echo "프로젝트 루트에서 실행하세요". 
    exit 1
fi

mkdir -p certs data/storage 

ls -ld certs data/storage 

echo "실행 환경 디렉터리 준비 완료" 