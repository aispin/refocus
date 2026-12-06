#!/usr/bin/env bash
# Refocus 公测安装脚本（ad-hoc 签名，不经 App Store）
set -euo pipefail

# 兼容改名前的环境变量，方便老脚本继续用
BASE="${REFOCUS_BASE_URL:-${PETFOCUS_BASE_URL:-https://aispin.github.io/refocus/releases}}"
VERSION=""
INSTALL_DIR="/Applications"
LAUNCH=1
ZIP=""

usage() {
  cat <<'EOF'
用法：install.sh [选项]
  --version <v>        安装指定版本（默认最新）
  --install-dir <dir>  安装目录（默认 /Applications，不可写时回退 ~/Applications）
  --zip <path>         使用本地 zip（离线安装/测试）
  --no-launch          安装后不启动
  -h, --help           显示帮助
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --version) VERSION="$2"; shift 2 ;;
    --install-dir) INSTALL_DIR="$2"; shift 2 ;;
    --zip) ZIP="$2"; shift 2 ;;
    --no-launch) LAUNCH=0; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "未知参数：$1"; usage; exit 2 ;;
  esac
done

ARCH="$(uname -m)"
if [[ "$ARCH" != "arm64" ]]; then
  echo "当前构建仅支持 Apple Silicon（arm64），检测到 $ARCH。"
  exit 1
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if [[ -z "$ZIP" ]]; then
  if [[ -z "$VERSION" ]]; then
    VERSION="$(curl -fsSL --max-time 15 "$BASE/latest/VERSION.txt" | tr -d '[:space:]')" || true
  fi
  if [[ -z "$VERSION" ]]; then
    echo "无法获取最新版本号（$BASE/latest/VERSION.txt）。"
    exit 1
  fi
  FILE="Refocus-${VERSION}-arm64.zip"
  URL="$BASE/${VERSION}/${FILE}"
  echo "==> 下载 $URL"
  curl -fL --retry 3 --retry-delay 2 -o "$TMP/$FILE" "$URL"
  EXPECTED="$(curl -fsSL --max-time 20 "$BASE/${VERSION}/checksums.txt" 2>/dev/null | awk -v f="$FILE" '$2==f {print $1}')" || true
  if [[ -n "$EXPECTED" ]]; then
    ACTUAL="$(shasum -a 256 "$TMP/$FILE" | awk '{print $1}')"
    [[ "$EXPECTED" == "$ACTUAL" ]] || { echo "SHA256 校验失败"; exit 1; }
    echo "==> 校验通过"
  fi
  ZIP="$TMP/$FILE"
fi

echo "==> 解压"
ditto -x -k "$ZIP" "$TMP/unpack"
APP="$TMP/unpack/Refocus.app"
[[ -d "$APP" ]] || { echo "安装包内没有 Refocus.app"; exit 1; }

echo "==> 签名校验"
codesign --verify --deep --strict "$APP" || { echo "签名校验失败"; exit 1; }

TARGET="$INSTALL_DIR/Refocus.app"
mkdir -p "$INSTALL_DIR" 2>/dev/null || true
if [[ ! -w "$INSTALL_DIR" ]]; then
  INSTALL_DIR="$HOME/Applications"
  TARGET="$INSTALL_DIR/Refocus.app"
  echo "==> $INSTALL_DIR 不可写，改为 $TARGET"
fi

pkill -x Refocus 2>/dev/null || true
rm -rf "$TARGET"
ditto "$APP" "$TARGET"
xattr -dr com.apple.quarantine "$TARGET" 2>/dev/null || true

# 改名前的安装不会被覆盖，提醒一句而不是擅自删用户的 App
for old in "$INSTALL_DIR/PetFocus.app" "/Applications/PetFocus.app"; do
  if [[ -d "$old" ]]; then
    echo "==> 发现旧版 $old（改名前的安装），确认不再需要可手动删除"
    break
  fi
done

echo "==> 已安装到 $TARGET"
if [[ "$LAUNCH" -eq 1 ]]; then
  open "$TARGET"
  echo "==> 已启动。菜单栏会出现计时器图标。"
else
  echo "==> 未启动（--no-launch）。"
fi
