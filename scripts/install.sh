#!/usr/bin/env bash
# Docker 一键安装脚本（Linux / macOS），全程无需交互，支持远程管道执行。
#
# 用法：
#   Linux : curl -fsSL <脚本地址> | sudo bash
#   macOS : curl -fsSL <脚本地址> | bash
#
# 传入环境变量：
#   Linux : curl -fsSL <脚本地址> | sudo REGISTRY_MIRRORS=https://mirror.example.com bash
#   macOS : curl -fsSL <脚本地址> | REGISTRY_MIRRORS=https://mirror.example.com bash
#
# 可选环境变量：
#   DOCKER_MIRROR      Linux 安装 docker-ce 使用的软件源镜像，默认 Aliyun（可选 AzureChinaCloud，设为空则用官方源）
#   REGISTRY_MIRRORS   镜像加速地址，多个用英文逗号分隔；设为 none 则不写入 registry-mirrors
main() {
  set -euo pipefail

  DOCKER_MIRROR="${DOCKER_MIRROR-Aliyun}"
  DEFAULT_REGISTRY_MIRRORS="https://docker.m.daocloud.io,https://docker.1ms.run"
  REGISTRY_MIRRORS="${REGISTRY_MIRRORS:-$DEFAULT_REGISTRY_MIRRORS}"

  log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
  warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*" >&2; }
  die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }

  OS="$(uname -s)"
  ARCH="$(uname -m)"

  # 以 root 身份执行命令（已经是 root 时直接执行）
  as_root() {
    if [ "$(id -u)" -eq 0 ]; then
      "$@"
    elif command -v sudo >/dev/null 2>&1; then
      sudo "$@" </dev/null
    else
      die "需要 root 权限，请使用 sudo 运行本脚本"
    fi
  }

  # 生成 registry-mirrors 的 JSON 数组内容
  mirrors_json() {
    local out="" m
    local IFS=','
    for m in $REGISTRY_MIRRORS; do
      m="$(printf '%s' "$m" | tr -d '[:space:]')"
      [ -z "$m" ] && continue
      case "$m" in
        *[!A-Za-z0-9:/._-]*) die "镜像地址包含非法字符：$m" ;;
      esac
      [ -n "$out" ] && out="$out, "
      out="$out\"$m\""
    done
    printf '%s' "$out"
  }

  # 写入 daemon.json：备份旧文件；若系统有 python3 则合并已有配置，否则直接覆盖
  write_daemon_json() {
    local file="$1" dir list tmp backup
    dir="$(dirname "$file")"
    if [ "$REGISTRY_MIRRORS" = "none" ]; then
      log "REGISTRY_MIRRORS=none，跳过镜像加速配置"
      return 0
    fi
    list="$(mirrors_json)"
    [ -z "$list" ] && return 0

    mkdir -p "$dir"
    if [ -f "$file" ]; then
      backup="$file.bak.$(date +%Y%m%d%H%M%S)"
      cp -p "$file" "$backup"
      log "已备份原有配置：$backup"
    fi

    tmp="$(mktemp)"
    if [ -f "$file" ] && command -v python3 >/dev/null 2>&1 &&
       python3 - "$file" "[$list]" >"$tmp" 2>/dev/null <<'PY'
import json, sys
path, mirrors = sys.argv[1], json.loads(sys.argv[2])
with open(path) as f:
    text = f.read().strip()
cfg = json.loads(text) if text else {}
if not isinstance(cfg, dict):
    raise SystemExit(1)
cfg["registry-mirrors"] = mirrors
print(json.dumps(cfg, indent=2, ensure_ascii=False))
PY
    then
      :
    else
      if [ -f "$file" ]; then
        warn "无法合并原有 $file，将直接覆盖（原文件已备份）"
      fi
      {
        printf '{\n  "registry-mirrors": [\n'
        local first=1 item
        local IFS=','
        for item in $REGISTRY_MIRRORS; do
          item="$(printf '%s' "$item" | tr -d '[:space:]')"
          [ -z "$item" ] && continue
          [ "$first" -eq 1 ] || printf ',\n'
          printf '    "%s"' "$item"
          first=0
        done
        printf '\n  ]\n}\n'
      } >"$tmp"
    fi
    mv "$tmp" "$file"
    chmod 644 "$file"
    log "已写入 $file"
  }

  install_linux() {
    command -v curl >/dev/null 2>&1 || die "请先安装 curl"

    if command -v docker >/dev/null 2>&1; then
      log "检测到已安装 Docker，跳过安装"
    else
      log "使用 Docker 官方脚本安装（镜像源：${DOCKER_MIRROR:-官方}）"
      local args=(docker)
      [ -n "$DOCKER_MIRROR" ] && args+=(--mirror "$DOCKER_MIRROR")
      curl -fsSL https://get.docker.com -o /tmp/get-docker.sh </dev/null
      as_root sh /tmp/get-docker.sh "${args[@]}" </dev/null
      rm -f /tmp/get-docker.sh
    fi

    if command -v systemctl >/dev/null 2>&1; then
      log "启动 Docker 并设置开机自启"
      as_root systemctl enable --now docker </dev/null
    else
      warn "未检测到 systemctl，请手动启动 dockerd"
    fi

    local target_user="${SUDO_USER:-${USER:-}}"
    if [ -n "$target_user" ] && [ "$target_user" != "root" ]; then
      log "将用户 $target_user 加入 docker 用户组"
      getent group docker >/dev/null 2>&1 || as_root groupadd docker
      as_root usermod -aG docker "$target_user" </dev/null
    fi

    # 先在临时目录生成 daemon.json（含备份处理），再以 root 权限安装到 /etc/docker
    local stage
    stage="$(mktemp -d)"
    if [ -f /etc/docker/daemon.json ]; then
      cp -p /etc/docker/daemon.json "$stage/daemon.json" 2>/dev/null || as_root cat /etc/docker/daemon.json > "$stage/daemon.json"
    fi
    write_daemon_json "$stage/daemon.json"
    if [ -f "$stage/daemon.json" ]; then
      as_root mkdir -p /etc/docker
      for b in "$stage"/daemon.json.bak.*; do
        [ -f "$b" ] && as_root cp -p "$b" "/etc/docker/$(basename "$b")"
      done
      as_root install -m 644 "$stage/daemon.json" /etc/docker/daemon.json
    fi
    rm -rf "$stage"

    if command -v systemctl >/dev/null 2>&1; then
      as_root systemctl daemon-reload
      as_root systemctl restart docker
    fi

    echo
    docker --version </dev/null || as_root docker --version </dev/null
    log "安装完成。若提示 permission denied，请重新登录后再使用 docker 命令。"
  }

  install_macos() {
    local dmg_arch url tmp dmg mount
    case "$ARCH" in
      arm64|aarch64) dmg_arch="arm64" ;;
      x86_64)        dmg_arch="amd64" ;;
      *) die "不支持的 macOS 架构：$ARCH" ;;
    esac
    url="https://desktop.docker.com/mac/main/$dmg_arch/Docker.dmg"

    tmp="$(mktemp -d)"
    dmg="$tmp/Docker.dmg"
    if [ -d /Applications/Docker.app ]; then
      log "检测到已安装 Docker.app，跳过下载安装"
    else
      log "下载 Docker Desktop（$dmg_arch）"
      curl -fL --retry 3 --progress-bar -o "$dmg" "$url" </dev/null

      log "挂载安装镜像并复制到 /Applications"
      mount="/Volumes/DockerInstall.$$"
      hdiutil attach -nobrowse -quiet -mountpoint "$mount" "$dmg" >/dev/null
          [ -d "$mount/Docker.app" ] || { hdiutil detach -quiet "$mount" || true; die "未在安装镜像中找到 Docker.app"; }
      rm -rf /Applications/Docker.app
      cp -R "$mount/Docker.app" /Applications/
      hdiutil detach -quiet "$mount" || hdiutil detach -force -quiet "$mount" || true
    fi
    rm -rf "$tmp"

    write_daemon_json "$HOME/.docker/daemon.json"

    log "启动 Docker Desktop"
    open -a /Applications/Docker.app || open /Applications/Docker.app
    echo
    log "安装完成。首次打开时按提示授权，登录界面可点击 Skip 跳过；等待菜单栏图标就绪后运行 docker --version 验证。"
  }

  case "$OS" in
    Linux)  install_linux ;;
    Darwin) install_macos ;;
    *) die "不支持的操作系统：$OS（仅支持 Linux 和 macOS，Windows 请使用 install.ps1）" ;;
  esac
}

# exit 防止管道末尾的多余内容被继续执行
main "$@"
exit
