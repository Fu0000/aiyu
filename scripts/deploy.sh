#!/usr/bin/env bash
# ================================================================
# 服务器部署脚本（阿里云证书版，无需 certbot）
# 用法：./scripts/deploy.sh
# ================================================================
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
info()  { echo -e "${GREEN}[INFO]${NC} $*"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
error() { echo -e "${RED}[ERROR]${NC} $*"; exit 1; }

command -v docker &>/dev/null || error "请先安装 Docker"

# ── 1. 初始化 .env ───────────────────────────────────────────────
if [ ! -f .env ]; then
  info "生成 .env..."
  cp .env.example .env
  SECRET=$(openssl rand -hex 32)
  sed -i "s|请替换为随机字符串|${SECRET}|g" .env
  warn "请设置 .env 中的 ADMIN_PASSWORD，然后重新运行此脚本"
  exit 1
fi

# 校验必填项
grep -q "请修改" .env && error ".env 中 ADMIN_PASSWORD 尚未修改，请先设置"

# ── 2. 校验证书文件 ──────────────────────────────────────────────
[ -f nginx/ssl/aiyu.hichuhai.com.pem ] || error "证书文件不存在: nginx/ssl/aiyu.hichuhai.com.pem"
[ -f nginx/ssl/aiyu.hichuhai.com.key ] || error "证书文件不存在: nginx/ssl/aiyu.hichuhai.com.key"
info "证书文件检查通过"

# ── 3. 创建数据目录 ──────────────────────────────────────────────
mkdir -p data logs backups

# ── 4. 构建镜像 ─────────────────────────────────────────────────
info "构建 Docker 镜像..."
docker compose -f docker-compose-prod.yml build

# ── 5. 启动服务 ─────────────────────────────────────────────────
info "启动服务..."
docker compose -f docker-compose-prod.yml up -d

# ── 6. 等待健康检查 ──────────────────────────────────────────────
info "等待服务就绪..."
for i in $(seq 1 12); do
  HTTP=$(curl -sk -o /dev/null -w "%{http_code}" https://aiyu.hichuhai.com/health 2>/dev/null || echo "000")
  if [ "$HTTP" = "200" ]; then
    echo ""
    info "✅ 部署成功！"
    info "   访问地址: https://aiyu.hichuhai.com"
    info "   查看日志: docker compose -f docker-compose-prod.yml logs -f"
    exit 0
  fi
  echo -n "."
  sleep 5
done

echo ""
warn "服务未响应，查看日志排查："
warn "  docker compose -f docker-compose-prod.yml logs --tail=50"
