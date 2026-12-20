#!/usr/bin/env bash
# 首次安装。Linux 可通过 DOCKER_MIRROR=Aliyun 选择下载源。
main() {
  set -euo pipefail
  die() { echo "[Docker] $*" >&2; exit 1; }
  if command -v docker >/dev/null 2>&1 || [ -d /Applications/Docker.app ] ||
     [ -d /var/lib/docker ] || [ -f /etc/docker/daemon.json ]; then
    echo "检测到 Docker 或原有配置，已跳过。请按教程验证已有安装。"
    return 0
  fi
  tmp=$(mktemp -d)
  trap 'rm -f "$tmp/get-docker.sh" "$tmp/Docker.dmg"; rmdir "$tmp" 2>/dev/null || true' EXIT
  case "$(uname -s)" in
    Linux)
      [ "$(id -u)" -eq 0 ] || die "请按教程使用 sudo bash"
      [ -d /run/systemd/system ] || die "请在使用 systemd 的 Linux 上运行"
      curl -fsSL https://get.docker.com -o "$tmp/get-docker.sh"
      if [ -n "${DOCKER_MIRROR:-}" ]; then
        sh "$tmp/get-docker.sh" --mirror "$DOCKER_MIRROR" </dev/null
      else
        sh "$tmp/get-docker.sh" </dev/null
      fi
      systemctl enable --now docker
      docker info >/dev/null || die "引擎未就绪，请运行 sudo systemctl status docker"
      docker compose version || die "请安装 Docker Compose 插件"
      docker run --rm hello-world || die "示例容器未运行成功，请检查网络并重试 sudo docker run --rm hello-world"
      if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ]; then
        usermod -aG docker "$SUDO_USER"
        echo "请退出系统并重新登录，让当前用户的 Docker 权限生效。"
      fi
      echo "Docker 安装成功！"
      ;;
    Darwin)
      [ "$(id -u)" -ne 0 ] || die "Mac 请不要加 sudo"
      case "$(uname -m)" in
        arm64) arch=arm64 ;;
        x86_64) arch=amd64 ;;
        *) die "不支持此处理器架构" ;;
      esac
      echo "正在下载 Docker Desktop..."
      curl -fL --retry 3 -o "$tmp/Docker.dmg" "https://desktop.docker.com/mac/main/$arch/Docker.dmg"
      mount="$tmp/volume"
      hdiutil attach -nobrowse -quiet -mountpoint "$mount" "$tmp/Docker.dmg"
      if ! cp -R "$mount/Docker.app" /Applications/; then
        hdiutil detach "$mount" || true
        die "复制失败，请改用手动安装"
      fi
      hdiutil detach "$mount"
      open /Applications/Docker.app
      echo "请按提示完成授权，启动后新开终端，运行 docker run --rm hello-world 验证。"
      ;;
    *) die "请按教程选择对应系统的命令" ;;
  esac
}
main "$@"
