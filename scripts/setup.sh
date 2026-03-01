#!/usr/bin/env bash
# ================================================================
# 初始化环境：创建 venv、安装依赖、构建前端
# ================================================================
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_ROOT"

echo "==> [1/4] 创建 Python 虚拟环境（uv）..."
uv venv .venv --python 3.11

echo "==> [2/4] 安装 Python 依赖..."
# 跳过 nuitka 等编译工具，加速安装
uv pip install -r requirements.txt --exclude-newer 2030-01-01 \
  2>&1 | tee logs/setup-python.log

echo "==> [3/4] 安装 Playwright 浏览器..."
.venv/bin/python -m playwright install chromium 2>&1 | tee -a logs/setup-python.log

echo "==> [4/4] 构建前端..."
cd frontend
npm install 2>&1 | tee "$PROJECT_ROOT/logs/setup-frontend.log"
npm run build 2>&1 | tee -a "$PROJECT_ROOT/logs/setup-frontend.log"
cd "$PROJECT_ROOT"

echo ""
echo "✅ 环境初始化完成，运行 ./scripts/start.sh 启动服务"
