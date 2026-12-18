#!/usr/bin/env bash
# =====================================================================
# PixelShooter uninstaller (Linux / macOS)
# 卸载 setup.sh 安装的游戏：应用本体、可选删除配置与存档。
# Repo: https://github.com/SashaMC-Minecraft/PixelShooter
#
# Usage / 用法:
#   bash uninstall.sh                interactive / 交互确认
#   bash uninstall.sh --yes          remove everything, no prompts
#   bash uninstall.sh --keep-data    只删程序，保留配置
# =====================================================================
set -u

GREEN='\033[32m'; YEL='\033[33m'; RED='\033[31m'; NC='\033[0m'
ok()   { printf '%b[ok] %s%b\n' "$GREEN" "$1" "$NC"; }
info() { printf '%b[..] %s%b\n' "$YEL" "$1" "$NC"; }
die()  { printf '%b[x] %s%b\n' "$RED" "$1" "$NC" >&2; exit 1; }

ASSUME_YES=0; KEEP_DATA=0
for a in "$@"; do
  case "$a" in
    --yes|-y)     ASSUME_YES=1 ;;
    --keep-data)  KEEP_DATA=1 ;;
    *) die "未知参数 / unknown option: $a" ;;
  esac
done

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) die "Windows 用户请运行 uninstall.bat / on Windows run uninstall.bat" ;;
  Linux|Darwin) : ;;
  *) die "不支持的系统 / unsupported OS: $(uname -s)" ;;
esac

JARDIR="$HOME/.local/share/pixelshooter"

# self-relocation: if this script lives inside its own delete list,
# re-run from a temp copy so removing the folder cannot break bash.
SELF="$(cd "$(dirname "$0")" 2>/dev/null && pwd)/$(basename "$0")"
case "$SELF" in
  "$JARDIR/uninstall.sh")
    T="$(mktemp "${TMPDIR:-/tmp}/ps-uninstall-XXXXXX.sh")"
    cp "$SELF" "$T" && chmod +x "$T" && bash "$T" "$@"
    RC=$?; rm -f "$T"; exit $RC ;;
esac

SUDO=""
[ "$(id -u)" != "0" ] && command -v sudo >/dev/null 2>&1 && SUDO="sudo"

confirm() { # $1=prompt -> 0 yes
  [ "$ASSUME_YES" = 1 ] && return 0
  printf '%b%s [y/N] %b' "$YEL" "$1" "$NC"
  read -r ans || return 1
  case "$ans" in y|Y|yes|YES) return 0 ;; *) return 1 ;; esac
}

banner() {
  printf '%b' "$GREEN"
  echo " =========================================="
  echo "   PixelShooter  -  uninstall"
  echo "   (c) SashaMC 2026"
  echo " =========================================="
  printf '%b\n' "$NC"
}
banner

confirm "确定要卸载 PixelShooter 吗? / Remove PixelShooter?" || { info "已取消 / cancelled"; exit 0; }

FOUND=0

# ---- macOS app bundles ----
for D in "/Applications" "$HOME/Applications"; do
  if [ -d "$D/PixelShooter.app" ]; then
    info "removing $D/PixelShooter.app ..."
    $SUDO rm -rf "$D/PixelShooter.app" 2>/dev/null || rm -rf "$D/PixelShooter.app" 2>/dev/null
    if [ -d "$D/PixelShooter.app" ]; then
      die "无法删除 $D/PixelShooter.app（权限不足？）/ cannot remove, try with sudo"
    fi
    ok "已删除 $D/PixelShooter.app"
    FOUND=1
  fi
done

# ---- Linux packages ----
if command -v dpkg >/dev/null 2>&1 && dpkg -s pixelshooter >/dev/null 2>&1; then
  info "removing deb package ..."
  $SUDO apt-get remove --purge -y pixelshooter || $SUDO apt remove --purge -y pixelshooter || die "apt 卸载失败"
  ok "已通过 apt 卸载 pixelshooter"
  FOUND=1
elif command -v rpm >/dev/null 2>&1 && rpm -q pixelshooter >/dev/null 2>&1; then
  info "removing rpm package ..."
  if command -v dnf >/dev/null 2>&1; then
    $SUDO dnf remove -y pixelshooter || die "dnf 卸载失败"
  else
    $SUDO yum remove -y pixelshooter || die "yum 卸载失败"
  fi
  ok "已通过 dnf/yum 卸载 pixelshooter"
  FOUND=1
fi

# ---- universal-jar install dir ----
if [ -d "$JARDIR" ]; then
  info "removing $JARDIR ..."
  rm -rf "$JARDIR" || die "无法删除 $JARDIR"
  ok "已删除 $JARDIR"
  FOUND=1
fi

# ---- optional global settings ----
CFG="$HOME/.pixelshooter"
if [ -d "$CFG" ]; then
  if [ "$KEEP_DATA" = 1 ]; then
    info "保留配置 --keep-data: $CFG"
  elif confirm "同时删除配置与全局数据 $CFG ? / also remove settings?"; then
    rm -rf "$CFG" && ok "已删除 $CFG" || info "无法删除 $CFG"
  else
    info "保留配置 / settings kept: $CFG"
  fi
fi

# ---- leftover hint ----
if [ -d "$(pwd)/game/saves" ]; then
  info "提示：当前目录下还有 game/saves 存档，如需删除请手动清理 / leftover saves in ./game/saves"
fi

echo
if [ "$FOUND" = 0 ]; then
  info "未发现 PixelShooter 的安装痕迹 / nothing installed by setup.sh was found."
fi
printf '%b\n[ok] uninstall finished. Thanks for playing!%b\n\n' "$GREEN" "$NC"
exit 0
