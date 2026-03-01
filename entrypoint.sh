#!/usr/bin/env bash
# ================================================================
# 容器启动入口
# ================================================================
set -euo pipefail

# 确保数据目录存在
mkdir -p /app/data /app/logs /app/backups /app/static/uploads/images

echo "Starting 闲鱼超级管家..."
exec python Start.py
