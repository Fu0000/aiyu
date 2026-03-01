#!/usr/bin/env bash
# ================================================================
# 启动闲鱼超级管家后端服务
# ================================================================
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_ROOT"

if [ ! -d ".venv" ]; then
  echo "❌ 虚拟环境不存在，请先运行 ./scripts/setup.sh"
  exit 1
fi

echo "==> 启动服务，访问 http://localhost:8080"
echo "    默认账号: admin / admin123"
echo "    日志输出: logs/app.log"
echo "    Ctrl+C 停止"
echo ""

.venv/bin/python Start.py 2>&1 | tee logs/app.log
