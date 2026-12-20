# Docker 安装教程

**第一次安装？** 选下方的系统，复制命令一键安装。想手动操作就展开图文步骤。两种方式任选一种。

[Windows](#windows) · [macOS](#macos) · [Linux](#linux) · [安装遇到问题](#安装遇到问题)

适合个人电脑首次安装。已装过的用户请先按图文步骤末尾的方法验证。配图仅供参考。

## Windows

按 `Win + S`，搜索并打开 **系统信息**，可在「系统类型」查看是 x64 还是 ARM64。

按 `Win + S`，搜索 `PowerShell`，选择 **以管理员身份运行 → 是**。复制下面的命令，粘贴到窗口并按回车。

```powershell
irm https://raw.githubusercontent.com/AM-QAQ/docker-install/main/scripts/install.ps1 | iex
```

按提示重启电脑。打开 **Docker Desktop**，按提示完成设置，等待引擎启动。新开 PowerShell，运行下面的命令。

```powershell
docker run --rm hello-world
```

看到 **`Hello from Docker!`** 就成功了。

<details>
<summary>想手动安装？展开 Windows 图文步骤</summary>

### 1. 开启 Windows 功能

按 `Win + S` 搜索并打开 **启用或关闭 Windows 功能**。勾选 **适用于 Linux 的 Windows 子系统** 和 **虚拟机平台**，点 **确定**，按提示重启。

![Windows：启用或关闭 Windows 功能，勾选 WSL 与虚拟机平台](assets/win-step1-features.png)

### 2. 安装 WSL 2

按 `Win + S` 搜索 `PowerShell`，选择 **以管理员身份运行**，逐行运行。若电脑提示需要重启，先重启再继续。

```powershell
wsl --install --no-distribution
wsl --update
```

### 3. 安装 Docker Desktop

大多数电脑选择 [Windows 版（Intel / AMD）](../../releases/latest/download/docker-desktop-windows-x86_64-installer.exe)。只有系统类型显示 ARM 时才选 [Windows ARM 版](../../releases/latest/download/docker-desktop-windows-arm64-installer.exe)。

双击安装包。如有 **Use WSL 2 instead of Hyper-V** 选项，保持勾选，点 **Ok**，按提示完成安装并重启。

![Windows：Docker Desktop 安装程序配置界面](assets/win-step3-installer.png)

### 4. 验证

打开 **Docker Desktop**，按提示完成首次设置，等待引擎启动。新开 PowerShell 运行下面的命令。

```powershell
docker run --rm hello-world
```

看到 **`Hello from Docker!`** 就成功了。

![Windows：PowerShell 验证 Docker 安装](assets/win-step4-verify.png)

</details>

## macOS

按 `Command + 空格`，输入「终端」并回车。如需密码，输入电脑登录密码并回车，输入时屏幕不会显示字符。

```bash
curl -fsSL https://raw.githubusercontent.com/AM-QAQ/docker-install/main/scripts/install.sh | bash
```

打开 **Docker Desktop**，按提示完成设置，等待引擎启动。新开终端，运行下面的命令。

```sh
docker run --rm hello-world
```

看到 **`Hello from Docker!`** 就成功了。

<details>
<summary>想手动安装？展开 macOS 图文步骤</summary>

点击左上角 **苹果菜单 → 关于本机**，查看芯片类型。

![macOS：关于本机查看芯片类型](assets/mac-step1-chip.png)

M 系列芯片下载 [苹果芯片版](../../releases/latest/download/docker-desktop-macos-apple-silicon.dmg)，Intel 处理器下载 [Intel 版](../../releases/latest/download/docker-desktop-macos-intel.dmg)。

双击 `.dmg`，将 **Docker** 拖进 **Applications（应用程序）**。

![macOS：把 Docker 拖入 Applications](assets/mac-step2-dmg.png)

打开 **应用程序 → Docker**，按提示授权。等待引擎启动，新开终端运行下面的命令。

```sh
docker run --rm hello-world
```

看到 **`Hello from Docker!`** 就成功了。

![macOS：终端验证 Docker 安装](assets/mac-step3-verify.png)

</details>

## Linux

Ubuntu 或 Debian，需使用 systemd。打开终端（Ubuntu 可按 `Ctrl + Alt + T`）。脚本会将当前用户加入 docker 组，授予相当于管理员的权限。如需密码，输入电脑登录密码并回车，输入时屏幕不会显示字符。

```bash
curl -fsSL https://raw.githubusercontent.com/AM-QAQ/docker-install/main/scripts/install.sh | sudo bash
```

看到 **「Docker 安装成功」** 后，退出系统并重新登录。

<details>
<summary>想手动安装？展开 Linux 安装步骤</summary>

在 Ubuntu 或 Debian 的终端逐行运行。可先查看 [Docker 官方安装脚本](https://get.docker.com)。

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo systemctl enable --now docker
sudo docker compose version
sudo docker run --rm hello-world
```

看到 **`Hello from Docker!`** 就成功了。若还要用本系列的 Docker 数据库脚本，请运行 `sudo usermod -aG docker "$USER"` 并退出系统重新登录。这会授予当前用户相当于管理员的权限。

</details>

## 安装遇到问题

<details>
<summary>点击查看解决方法</summary>

**提示虚拟化未启用**　按 `Ctrl + Shift + Esc` 打开任务管理器，查看 **性能 → CPU → 虚拟化**。如果显示已禁用，请按电脑厂商的说明在 BIOS 中启用 Intel VT-x 或 AMD SVM，重启后再试。

**提示 WSL 版本过低**　以管理员身份打开 PowerShell，运行 `wsl --update`，然后重启电脑。

**提示无法连接引擎**　先打开 Docker Desktop，等待引擎启动。若只在下载 `hello-world` 时超时，检查网络后重试验证命令。

**脚本下载失败**　可展开对应系统的手动步骤。Linux 提示没有 `curl` 时，Ubuntu / Debian 可先运行 `sudo apt update && sudo apt install -y curl`。

</details>
