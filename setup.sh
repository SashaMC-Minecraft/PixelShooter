#!/usr/bin/env bash
# =====================================================================
# PixelShooter one-click installer (Linux / macOS)
# 一键安装程序：自动识别系统，从 GitHub Releases 下载并安装对应平台包
# Repo: https://github.com/SashaMC-Minecraft/PixelShooter
#
# Usage / 用法:
#   bash setup.sh                     install latest / 安装最新版
#   bash setup.sh --version v2.1      install a specific version / 安装指定版本
#   bash setup.sh --list              list available versions / 列出可用版本
#
# One-line / 一行命令:
#   curl -fsSL https://raw.githubusercontent.com/SashaMC-Minecraft/PixelShooter/main/setup.sh | bash
# =====================================================================
set -u

REPO="SashaMC-Minecraft/PixelShooter"
YML_URL="https://raw.githubusercontent.com/$REPO/main/latest.yml"
GREEN='\033[32m'; YEL='\033[33m'; RED='\033[31m'; DIM='\033[2m'; NC='\033[0m'

banner() {
  printf '%b' "$GREEN"
  echo " =========================================="
  echo "   PixelShooter  -  one-click setup"
  echo "   (c) SashaMC 2026"
  echo " =========================================="
  printf '%b\n' "$NC"
  printf '%b\n' "$DIM  Linux / macOS installer$NC"
}

die() { printf '%b[x] %s%b\n' "$RED" "$1" "$NC" >&2; exit 1; }
ok()  { printf '%b[ok] %s%b\n' "$GREEN" "$1" "$NC"; }
info(){ printf '%b[..] %s%b\n' "$YEL" "$1" "$NC"; }

http_get() { # $1=url $2=dest (- = stdout)
  if command -v curl >/dev/null 2>&1; then
    if [ "$2" = "-" ]; then curl -fsSL "$1"; else curl -fL --progress-bar -o "$2" "$1"; fi
  elif command -v wget >/dev/null 2>&1; then
    if [ "$2" = "-" ]; then wget -qO- "$1"; else wget -O "$2" "$1"; fi
  else
    die "需要 curl 或 wget / curl or wget required"
  fi
}

banner
OS="$(uname -s)"
ARCH="$(uname -m)"
case "$OS" in
  Linux|Darwin) : ;;
  MINGW*|MSYS*|CYGWIN*) die "Windows 用户请运行 setup.bat / on Windows run setup.bat (or setup.ps1)" ;;
  *) die "不支持的系统 / unsupported OS: $OS" ;;
esac

# ---- fetch download index -------------------------------------------------
TMPD="$(mktemp -d)"
trap 'rm -rf "$TMPD"' EXIT
YML="$TMPD/latest.yml"
info "获取下载索引 fetching latest.yml ..."
http_get "$YML_URL" "$YML" || die "无法下载 latest.yml（检查网络）/ cannot fetch index"

LATEST="$(awk '/^latest:/{print $2}' "$YML")"
[ -n "$LATEST" ] || die "latest.yml 解析失败 / bad index"

# ---- args -----------------------------------------------------------------
WANT="latest"
if [ "${1:-}" = "--list" ]; then
  echo "$LATEST (latest)"
  awk '/^  - tag:/{print $3}' "$YML" | grep -v "^$LATEST$"
  exit 0
fi
if [ "${1:-}" = "--version" ]; then
  WANT="${2:-}"
  [ -n "$WANT" ] || die "--version 需要参数，如 v2.1"
fi
[ "$WANT" = "--version" ] && die "用法错误 / bad usage"

# ---- pick platform --------------------------------------------------------
if [ "$OS" = "Darwin" ]; then
  if [ "$ARCH" = "arm64" ]; then KEY="macos_apple_silicon"; PLAT="macOS (Apple Silicon)"
  else KEY=""; PLAT="macOS (Intel)"; fi
else
  if command -v apt-get >/dev/null 2>&1; then KEY="linux_deb"; PLAT="Linux (.deb)"
  elif command -v dnf >/dev/null 2>&1 || command -v yum >/dev/null 2>&1; then KEY="linux_rpm"; PLAT="Linux (.rpm)"
  else KEY="universal_jar"; PLAT="Universal JAR"; fi
fi
# no native package -> fall back to universal jar
if [ -z "${KEY:-}" ]; then
  info "$PLAT 暂无原生安装包，回退到通用 JAR / falling back to universal JAR"
  KEY="universal_jar"; PLAT="Universal JAR"
fi
ok "平台 platform: $PLAT · 版本 version: $WANT"

resolve_url() {
  awk -v want="$1" -v tagsel="$WANT" -v latest="$LATEST" '
    /^  - tag:/        {cur=$3}
    /^      [a-z_]+:/  {plat=$1}
    /^        url:/    {
      t = (tagsel=="latest") ? latest : tagsel
      if (cur==t && plat==want":") { print $2; exit }
    }' "$YML"
}

URL="$(resolve_url "$KEY")"
[ -n "$URL" ] || die "索引中没有 $KEY 的下载地址（该版本可能无此平台包）"

# ---- download -------------------------------------------------------------
FILE="${URL##*/}"
info "下载 downloading $FILE ..."
http_get "$URL" "$TMPD/$FILE" || die "下载失败 / download failed"
ok "下载完成 / downloaded"

# ---- install --------------------------------------------------------------
SUDO=""
if [ "$(id -u)" != "0" ] && command -v sudo >/dev/null 2>&1; then SUDO="sudo"; fi

case "$KEY" in
  macos_apple_silicon)
    command -v unzip >/dev/null 2>&1 || die "需要 unzip：brew install unzip"
    unzip -q -o "$TMPD/$FILE" -d "$TMPD/x" || die "解压失败 / unzip failed"
    APP="$(find "$TMPD/x" -maxdepth 2 -name '*.app' | head -1)"
    [ -n "$APP" ] || die "安装包内未找到 .app"
    DEST="/Applications"
    [ -w "$DEST" ] || DEST="$HOME/Applications"; mkdir -p "$DEST"
    [ -d "$DEST/PixelShooter.app" ] && $SUDO rm -rf "$DEST/PixelShooter.app" 2>/dev/null
    mv "$APP" "$DEST/" || $SUDO mv "$APP" "$DEST/" || die "安装失败 / install failed"
    ok "已安装到 $DEST/PixelShooter.app"
    info "首次打开：右键图标 → 打开（应用未公证）/ right-click → Open on first launch"
    ;;
  linux_deb)
    info "installing .deb with $([ -n "$SUDO" ] && echo sudo || echo root) ..."
    $SUDO apt-get install -y "$TMPD/$FILE" || $SUDO apt install -y "$TMPD/$FILE" || die "安装失败 / install failed"
    ok "已通过 apt 安装，应用菜单启动 pixelshooter / launch from app menu"
    ;;
  linux_rpm)
    if command -v dnf >/dev/null 2>&1; then
      $SUDO dnf install -y "$TMPD/$FILE" || die "安装失败 / install failed"
    else
      $SUDO yum localinstall -y "$TMPD/$FILE" || die "安装失败 / install failed"
    fi
    ok "已通过 dnf/yum 安装，应用菜单启动 PixelShooter / launch from app menu"
    ;;
  universal_jar)
    command -v java >/dev/null 2>&1 || die "未检测到 Java：请先安装 JDK 11+ 再运行本脚本 / install Java 11+ first"
    DEST="$HOME/.local/share/pixelshooter"; mkdir -p "$DEST"
    mv "$TMPD/$FILE" "$DEST/PixelShooter.jar" || die "移动失败"
    ok "已保存至 $DEST/PixelShooter.jar"
    info "启动命令 / run with:  java -jar \"$DEST/PixelShooter.jar\""
    ;;
esac

# ---- fetch uninstaller -------------------------------------------------
UNDIR="$HOME/.local/share/pixelshooter"
mkdir -p "$UNDIR" 2>/dev/null
info "下载卸载程序 fetching uninstaller ..."
if http_get "https://raw.githubusercontent.com/$REPO/main/uninstall.sh" "$UNDIR/uninstall.sh" >/dev/null 2>&1; then
  chmod +x "$UNDIR/uninstall.sh"
  ok "卸载程序已保存 / uninstaller: bash \"$UNDIR/uninstall.sh\""
else
  info "卸载程序下载失败（不影响安装）/ could not fetch uninstaller (not fatal)"
fi

printf '%b\n\n  enjoy! 祝游戏愉快 · 已安装 version %s (%s)%b\n' "$GREEN" "${WANT#v}" "$LATEST" "$NC"
