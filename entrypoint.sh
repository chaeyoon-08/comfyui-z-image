#!/usr/bin/env bash
set -eo pipefail

MODEL_BASE="/ComfyUI/models"

download_url() {
    local url="$1"
    local folder="$2"
    local file_name
    file_name=$(basename "$url" | cut -d'?' -f1)
    local target="${MODEL_BASE}/${folder}/${file_name}"

    if [ -f "$target" ]; then
        echo "[ SKIP  ] ${folder}/${file_name} (이미 존재)"
        return 0
    fi

    echo "[ DOING ] ${folder}/${file_name}"
    wget -q --show-progress -O "$target" "$url"
    echo "[ OK    ] ${folder}/${file_name}"
}

DOWNLOAD_MAP=(
    "DIFFUSION_MODEL_URL:diffusion_models"
    "TEXT_ENCODER_URL:text_encoders"
    "VAE_URL:vae"
)

echo "[ START ] Z-Image-Turbo 모델 다운로드"

for entry in "${DOWNLOAD_MAP[@]}"; do
    var_name="${entry%%:*}"
    folder="${entry##*:}"
    url="${!var_name:-}"

    if [ -z "$url" ]; then
        echo "[ SKIP  ] ${var_name} (값 없음)"
        continue
    fi

    download_url "$url" "$folder"
done

echo "[ DONE  ] 모델 다운로드 완료"

SERVICE_HOST="0.0.0.0"
SERVICE_PORT="8188"

# 마운트가 Dockerfile 사전 생성 디렉토리를 덮기 때문에 마운트 후 여기서 재생성
mkdir -p /workspace/output /workspace/user

cd /ComfyUI

echo "[ START ] ComfyUI 기동 (host=${SERVICE_HOST}, port=${SERVICE_PORT})"
exec python main.py \
    --listen "${SERVICE_HOST}" \
    --port "${SERVICE_PORT}" \
    --output-directory /workspace/output \
    --user-directory /workspace/user
