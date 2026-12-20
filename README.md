# docker-install

<p align="center"><a href="#一一键安装脚本"><b>一键安装脚本</b></a> &nbsp;|&nbsp; <a href="#二手动安装"><b>手动安装</b></a> &nbsp;|&nbsp; <a href="#windows-manual"><b>Windows</b></a> &nbsp;|&nbsp; <a href="#macos-manual"><b>macOS</b></a> &nbsp;|&nbsp; <a href="#linux-manual"><b>Linux</b></a></p>

## 一、一键安装脚本

### Windows

以管理员身份打开 PowerShell：

```powershell
irm https://raw.githubusercontent.com/<owner>/docker-install/main/scripts/install.ps1 | iex
```

### macOS

```bash
curl -fsSL https://raw.githubusercontent.com/<owner>/docker-install/main/scripts/install.sh | bash
```

### Linux

```bash
curl -fsSL https://raw.githubusercontent.com/<owner>/docker-install/main/scripts/install.sh | sudo bash
```

> 无需下载仓库，自动安装 Docker 并配置镜像源。`<owner>` 发布后替换为实际 GitHub 用户名。

---

## 二、手动安装

### 下载安装包

| 系统 | 安装包 | 下载 |
| --- | --- | --- |
| Windows | x86_64 | [docker-desktop-windows-x86_64-installer.exe](../../releases/latest/download/docker-desktop-windows-x86_64-installer.exe) |
| Windows | ARM64 | [docker-desktop-windows-arm64-installer.exe](../../releases/latest/download/docker-desktop-windows-arm64-installer.exe) |
| macOS | Apple Silicon（M 系列） | [docker-desktop-macos-apple-silicon.dmg](../../releases/latest/download/docker-desktop-macos-apple-silicon.dmg) |
| macOS | Intel | [docker-desktop-macos-intel.dmg](../../releases/latest/download/docker-desktop-macos-intel.dmg) |
| Linux | 离线静态包 x86_64 / ARM64 | [前往 Releases](../../releases/latest) |

> 安装包由 GitHub Actions 每周自动从 Docker 官方同步到 [Releases](../../releases/latest)。

<h3 id="windows-manual">Windows</h3>

#### 第 1 步：开启「虚拟机平台」与「WSL」功能

按 `Win` 键搜索并打开 **启用或关闭 Windows 功能**，勾选 **适用于 Linux 的 Windows 子系统** 和 **虚拟机平台**，点击 **确定** 后重启电脑（可在任务管理器 → 性能 → CPU 确认「虚拟化：已启用」）。

![Windows：启用或关闭 Windows 功能，勾选 WSL 与虚拟机平台](assets/win-step1-features.png)

#### 第 2 步：安装 WSL 2

以**管理员身份**打开 PowerShell，运行以下命令，完成后**重启电脑**：

```powershell
wsl --install
```

![Windows：管理员 PowerShell 运行 wsl --install](assets/win-step2-wsl.png)

#### 第 3 步：下载并运行安装包

从上方下载表格下载对应架构的安装包，双击运行，保持勾选 **Use WSL 2 instead of Hyper-V**，点击 **Ok** 完成安装。

![Windows：Docker Desktop 安装程序配置界面](assets/win-step3-installer.png)

#### 第 4 步：启动并验证

打开 **Docker Desktop**，等待左下角状态变绿后，打开 PowerShell 运行：

```powershell
docker --version
docker compose version
docker run hello-world
```

首次打开可点击 **Skip** 跳过账号登录，不登录不影响使用。

![Windows：PowerShell 验证 Docker 安装](assets/win-step4-verify.png)

---

<h3 id="macos-manual">macOS</h3>

#### 第 1 步：确认芯片类型

点击左上角 **苹果菜单 → 关于本机**，确认是 **Apple Silicon（M 系列）** 还是 **Intel** 芯片。

![macOS：关于本机查看芯片类型](assets/mac-step1-chip.png)

#### 第 2 步：安装 Docker

下载对应版本的 `Docker.dmg` 并双击打开，把 **Docker** 图标拖入 **Applications** 文件夹。

![macOS：把 Docker 拖入 Applications](assets/mac-step2-dmg.png)

#### 第 3 步：启动并验证

打开 **Docker**，按提示输入密码完成授权，然后在「终端」中运行：

```bash
docker --version
docker run hello-world
```

首次打开可点击 **Skip** 跳过账号登录，不登录不影响使用。

![macOS：终端验证 Docker 安装](assets/mac-step3-verify.png)

---

<h3 id="linux-manual">Linux</h3>

#### 第 1 步：安装 Docker

运行官方一键安装脚本（Ubuntu / Debian 也可改用官方 APT 源）：

```bash
curl -fsSL https://get.docker.com | sudo bash -s docker --mirror Aliyun
```

离线环境可下载本仓库 Releases 的 `.tgz`，解压后复制到 `/usr/bin/`：

```bash
tar -xzf linux-x86_64-docker-<版本>.tgz
sudo cp docker/* /usr/bin/
```

#### 第 2 步：免 sudo 并启动服务

```bash
sudo usermod -aG docker $USER && newgrp docker
sudo systemctl enable --now docker
```

#### 第 3 步：验证安装

```bash
docker --version
docker run hello-world
```

![Linux：终端安装并验证 Docker](assets/linux-step1-install.png)
