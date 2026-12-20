& {
    # Docker Desktop 一键安装脚本（Windows，需以管理员身份运行 PowerShell），全程无需交互，支持 irm | iex 远程执行。
    #
    # 用法（管理员 PowerShell）：
    #   irm <脚本地址> | iex
    #   传入环境变量：$env:REGISTRY_MIRRORS = 'https://mirror.example.com'; irm <脚本地址> | iex
    #
    # 可选环境变量：
    #   REGISTRY_MIRRORS   镜像加速地址，多个用英文逗号分隔；设为 none 则不写入 registry-mirrors

    $ErrorActionPreference = 'Stop'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    $DefaultRegistryMirrors = 'https://docker.m.daocloud.io,https://docker.1ms.run'
    $RegistryMirrors = if ($env:REGISTRY_MIRRORS) { $env:REGISTRY_MIRRORS } else { $DefaultRegistryMirrors }

    function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }

    # 检查管理员权限
    $identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw '请以管理员身份运行 PowerShell 后再执行本脚本。'
    }

    $rebootNeeded = $false

    # 1. 启用 WSL 与虚拟机平台
    foreach ($feature in @('Microsoft-Windows-Subsystem-Linux', 'VirtualMachinePlatform')) {
        Write-Step "启用 Windows 功能：$feature"
        $p = Start-Process -FilePath 'dism.exe' -ArgumentList '/online', '/enable-feature', "/featurename:$feature", '/all', '/norestart' -Wait -PassThru -NoNewWindow
        if ($p.ExitCode -eq 3010) {
            $rebootNeeded = $true
        } elseif ($p.ExitCode -ne 0) {
            throw "启用 $feature 失败，dism 退出码：$($p.ExitCode)"
        }
    }

    # 2. 安装 / 更新 WSL 2
    Write-Step '设置 WSL 默认版本为 2'
    try {
        & wsl.exe --set-default-version 2 | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "wsl exit $LASTEXITCODE" }
    } catch {
        Write-Step '未检测到可用的 WSL，正在安装 WSL 2'
        & wsl.exe --install --no-distribution
        $rebootNeeded = $true
    }
    try { & wsl.exe --update | Out-Null } catch { }

    # 3. 按架构下载 Docker Desktop 安装包
    $arch = $env:PROCESSOR_ARCHITECTURE
    if ($env:PROCESSOR_ARCHITEW6432) { $arch = $env:PROCESSOR_ARCHITEW6432 }
    switch ($arch) {
        'AMD64' { $dlArch = 'amd64'; $fileArch = 'x86_64' }
        'ARM64' { $dlArch = 'arm64'; $fileArch = 'arm64' }
        default { throw "不支持的系统架构：$arch" }
    }

    $installed = Test-Path (Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe')
    if ($installed) {
        Write-Step '检测到已安装 Docker Desktop，跳过下载安装'
    } else {
        $installer = Join-Path $env:TEMP "docker-desktop-windows-$fileArch-installer.exe"
        $url = "https://desktop.docker.com/win/main/$dlArch/Docker%20Desktop%20Installer.exe"
        Write-Step "下载 Docker Desktop 安装包（$fileArch）"
        Invoke-WebRequest -Uri $url -OutFile $installer -UseBasicParsing

        # 4. 静默安装
        Write-Step '静默安装 Docker Desktop（WSL 2 后端）'
        $p = Start-Process -FilePath $installer -ArgumentList 'install', '--quiet', '--accept-license', '--backend=wsl-2' -Wait -PassThru
        if ($p.ExitCode -ne 0) {
            throw "Docker Desktop 安装失败，退出码：$($p.ExitCode)"
        }
        Remove-Item $installer -Force -ErrorAction SilentlyContinue
    }

    # 5. 配置镜像加速
    if ($RegistryMirrors -ne 'none') {
        $mirrors = @($RegistryMirrors.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        $dockerDir = Join-Path $env:USERPROFILE '.docker'
        $daemonFile = Join-Path $dockerDir 'daemon.json'
        New-Item -ItemType Directory -Path $dockerDir -Force | Out-Null

        $config = [ordered]@{}
        if (Test-Path $daemonFile) {
            $backup = "$daemonFile.bak.$(Get-Date -Format 'yyyyMMddHHmmss')"
            Copy-Item $daemonFile $backup -Force
            Write-Step "已备份原有配置：$backup"
            try {
                $existing = Get-Content $daemonFile -Raw | ConvertFrom-Json
                if ($existing) {
                    foreach ($prop in $existing.PSObject.Properties) { $config[$prop.Name] = $prop.Value }
                }
            } catch {
                Write-Warning "原有 $daemonFile 不是有效 JSON，将直接覆盖（原文件已备份）"
                $config = [ordered]@{}
            }
        }
        $config['registry-mirrors'] = $mirrors

        $json = $config | ConvertTo-Json -Depth 10
        [IO.File]::WriteAllText($daemonFile, $json, (New-Object Text.UTF8Encoding($false)))
        Write-Step "已写入 $daemonFile"
    }

    # 6. 结果提示
    Write-Host ''
    if ($rebootNeeded) {
        Write-Host '安装完成：需要重启电脑。重启后打开 Docker Desktop，首次登录界面可点击 Skip 跳过。' -ForegroundColor Yellow
    } else {
        Write-Host '安装完成：建议重启电脑后再打开 Docker Desktop，首次登录界面可点击 Skip 跳过。' -ForegroundColor Green
    }
    Write-Host '验证命令：docker --version ; docker compose version ; docker run hello-world'
}
