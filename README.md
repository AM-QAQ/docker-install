<p align="center">
  <img src="assets/overview-flow.png" alt="docker-install 安装流程总览" width="100%">
</p>

<h1 align="center">docker-install</h1>

<p align="center">Docker 安装教程：Windows / macOS / Linux 三端图文分步讲解，安装包由 GitHub Actions 每周自动同步，可直接从本仓库下载。</p>

<p align="center">
  <a href="#windows-安装"><b>Windows</b></a> ·
  <a href="#macos-安装"><b>macOS</b></a> ·
  <a href="#linux-安装"><b>Linux</b></a> ·
  <a href="#直接从仓库下载安装包"><b>直接下载安装包</b></a> ·
  <a href="#常用配置与常见问题"><b>常见问题</b></a>
</p>

---

## 直接从仓库下载安装包

所有安装包都来自 Docker 官方地址，由 [GitHub Actions](.github/workflows/sync-packages.yml) **每周一 10:00（北京时间）** 自动检查并同步到本仓库的 Releases，同时生成 `SHA256SUMS.txt` 用于校验文件完整性。

| 系统 | 架构 | 安装包 | 下载 |
| --- | --- | --- | --- |
| Windows | x86_64（Intel / AMD） | `docker-desktop-windows-x86_64-installer.exe` | [下载](../../releases/latest/download/docker-desktop-windows-x86_64-installer.exe) |
| Windows | ARM64（Snapdragon 等） | `docker-desktop-windows-arm64-installer.exe` | [下载](../../releases/latest/download/docker-desktop-windows-arm64-installer.exe) |
| macOS | Apple Silicon（M 系列） | `docker-desktop-macos-apple-silicon.dmg` | [下载](../../releases/latest/download/docker-desktop-macos-apple-silicon.dmg) |
| macOS | Intel | `docker-desktop-macos-intel.dmg` | [下载](../../releases/latest/download/docker-desktop-macos-intel.dmg) |
| Linux | x86_64 静态包 | `linux-x86_64-docker-<版本>.tgz` | [前往 Releases](../../releases/latest) |
| Linux | ARM64（aarch64）静态包 | `linux-aarch64-docker-<版本>.tgz` | [前往 Releases](../../releases/latest) |
| Linux | 通用 | `get-docker.sh`（官方一键安装脚本） | [下载](../../releases/latest/download/get-docker.sh) |
| 全部 | — | `SHA256SUMS.txt`（校验文件） | [下载](../../releases/latest/download/SHA256SUMS.txt) |

> [!TIP]
> 查看全部版本与文件：前往 [**最新 Release 页面**](../../releases/latest)。Linux 静态包文件名中带有版本号，因此请在 Release 页面中点击对应文件下载。

校验下载的文件（可选）：

```bash
# Linux / macOS
sha256sum -c SHA256SUMS.txt --ignore-missing
```

```powershell
# Windows PowerShell：输出值与 SHA256SUMS.txt 中对应行一致即可
Get-FileHash .\docker-desktop-windows-x86_64-installer.exe -Algorithm SHA256
```

---

## Windows 安装

![Windows 安装 Docker Desktop 流程图](assets/windows-install.png)

### 1. 前置条件：开启 WSL 2

- 系统要求：Windows 10 22H2 或 Windows 11，并在 BIOS/UEFI 中开启 CPU 虚拟化（Intel VT-x / AMD-V）。
- 以**管理员身份**打开 PowerShell，执行：

```powershell
wsl --install
```

- 安装完成后**重启电脑**。

### 2. 下载并运行安装包

1. 在上方[下载表格](#直接从仓库下载安装包)中，按 CPU 架构下载 `docker-desktop-windows-x86_64-installer.exe` 或 `docker-desktop-windows-arm64-installer.exe`。
2. 双击运行安装程序，保持勾选 **Use WSL 2 instead of Hyper-V**，点击 **Ok**。
3. 安装完成后按提示重启或注销。

### 3. 启动并验证

启动 **Docker Desktop**，等待左下角状态变为运行中，然后打开一个**新的** PowerShell 窗口：

```powershell
docker --version
docker compose version
docker run hello-world
```

看到版本号以及 `Hello from Docker!` 即表示安装成功。

### 4. 常见坑

- **提示 WSL 2 installation is incomplete**：在管理员 PowerShell 中执行 `wsl --update`，然后重启。
- **C 盘空间不足**：Docker 的 WSL 磁盘镜像默认放在 C 盘，可在 Docker Desktop 的 **Settings → Resources → Advanced** 中把 *Disk image location* 改到其他磁盘。

---

## macOS 安装

![macOS 安装 Docker Desktop 流程图](assets/macos-install.png)

### 1. 确认芯片架构

点击左上角 **苹果菜单 → 关于本机**：

| 显示内容 | 架构 | 应下载 |
| --- | --- | --- |
| 芯片：Apple M1 / M2 / M3 / M4 … | Apple Silicon（arm64） | `docker-desktop-macos-apple-silicon.dmg` |
| 处理器：Intel … | Intel（amd64） | `docker-desktop-macos-intel.dmg` |

也可以在“终端”执行 `uname -m`：输出 `arm64` 为 Apple Silicon，输出 `x86_64` 为 Intel。

### 2. 下载并安装

1. 下载对应的 `Docker.dmg` 并双击打开。
2. 把 **Docker** 图标拖到 **Applications（应用程序）** 文件夹。

### 3. 首次授权启动与验证

1. 在“应用程序”中打开 Docker，首次启动时按提示输入密码授权。
2. 选择推荐设置（Use recommended settings）。
3. 等待菜单栏的鲸鱼图标停止动画，打开“终端”执行：

```bash
docker --version
docker compose version
docker run hello-world
```

### 4. 常见坑

- **权限弹窗**：“Docker Desktop 想要进行更改”是正常的授权请求，输入开机密码即可。
- **Rosetta 2 提示**：Apple Silicon 上若提示安装 Rosetta，按提示执行 `softwareupdate --install-rosetta`，用于运行部分 amd64 镜像。

---

## Linux 安装

![Linux 安装 Docker Engine 流程图](assets/linux-install.png)

### 方式一：官方软件源或一键脚本（推荐，需联网）

**Ubuntu / Debian（官方 APT 源）**

```bash
# 安装依赖并添加 Docker 官方 GPG 密钥
sudo apt update
sudo apt install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# 添加软件源（Debian 请把 ubuntu 改为 debian）
REPO="https://download.docker.com/linux/ubuntu"   # Debian 改为 .../linux/debian
CODENAME="$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")"
ARCH="$(dpkg --print-architecture)"
echo "deb [arch=$ARCH signed-by=/etc/apt/keyrings/docker.asc] $REPO $CODENAME stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 安装 Docker Engine 与 Compose 插件
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

> [!NOTE]
> Debian 用户请把上面的 `REPO` 改为 `https://download.docker.com/linux/debian`。

**CentOS / Rocky / AlmaLinux（官方 DNF 源）**

```bash
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

**官方一键脚本（适合快速体验）**

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
# 也可以使用本仓库 Releases 中同步的 get-docker.sh
sudo sh get-docker.sh
```

### 方式二：使用本仓库的离线静态包

适合无法访问软件源的服务器。在 [最新 Release](../../releases/latest) 下载对应架构的 `.tgz`：

```bash
# 以 x86_64 为例，文件名中的版本号以实际下载为准
tar -xzf linux-x86_64-docker-29.10.2.tgz
sudo cp docker/* /usr/bin/

# 创建 systemd 服务并设置开机自启
sudo tee /etc/systemd/system/docker.service > /dev/null <<'EOF'
[Unit]
Description=Docker Application Container Engine
After=network-online.target
Wants=network-online.target

[Service]
Type=notify
ExecStart=/usr/bin/dockerd
Restart=always
LimitNOFILE=infinity
Delegate=yes

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
```

> [!NOTE]
> 静态包只包含 Docker Engine 和命令行，不含 Compose 插件。

### 配置非 root 用户免 sudo

```bash
sudo usermod -aG docker $USER
newgrp docker
```

`newgrp docker` 只对当前终端生效；重新登录后所有终端都会生效。

### 启动服务与验证

```bash
sudo systemctl enable --now docker
docker --version
docker compose version
docker run hello-world
```

---

## 常用配置与常见问题

### 配置国内镜像加速

**Linux**：编辑或新建 `/etc/docker/daemon.json`：

```json
{
  "registry-mirrors": [
    "https://your-mirror.example.com"
  ]
}
```

然后重启服务：

```bash
sudo systemctl daemon-reload
sudo systemctl restart docker
```

**Windows / macOS（Docker Desktop）**：打开 **Settings → Docker Engine**，在 JSON 中加入同样的 `registry-mirrors` 配置，点击 **Apply & restart**。

> [!NOTE]
> 请把 `https://your-mirror.example.com` 替换为你自己可用的镜像加速地址；公共镜像地址可能随时失效。

### 高频报错速查

| 报错信息 | 原因 | 解决办法 |
| --- | --- | --- |
| `permission denied while trying to connect to the Docker daemon socket` | 当前用户不在 `docker` 组 | 执行 `sudo usermod -aG docker $USER`，然后重新登录 |
| `Cannot connect to the Docker daemon` / `Is the docker daemon running?` | Docker 服务或 Docker Desktop 未启动 | Linux 执行 `sudo systemctl start docker`；Windows / macOS 先打开 Docker Desktop |
| `WSL 2 installation is incomplete` | WSL 内核过旧或未安装 | 管理员 PowerShell 执行 `wsl --update` 后重启 |

---

## 目录结构

```text
docker-install/
├── README.md                          # 本教程
├── assets/                            # 教程配图
├── .github/workflows/sync-packages.yml # 每周同步官方安装包
└── LICENSE
```

## 许可证

本仓库教程内容采用 [MIT License](LICENSE)。Docker 安装包版权归 Docker, Inc. 所有，使用时请遵守 [Docker 订阅服务协议](https://www.docker.com/legal/docker-subscription-service-agreement/)。
