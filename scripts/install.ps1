& {
    # Docker Desktop 首次安装。首次启动时请自行阅读许可协议。
    $ProgressPreference = 'SilentlyContinue'
    $ErrorActionPreference = 'Stop'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }

    # 检查管理员权限
    $identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        throw '请以管理员身份运行 PowerShell 后再执行本脚本。'
    }

    if ((Get-Command docker -ErrorAction SilentlyContinue) -or
        (Test-Path "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe") -or
        (Test-Path "$env:LOCALAPPDATA\Programs\DockerDesktop\Docker Desktop.exe")) {
        Write-Step '已检测到 Docker，未更改已有安装。请打开 Docker Desktop 后按教程验证。'
        return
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
    Write-Step '安装或更新 WSL 2'
    & wsl.exe --version *> $null
    if ($LASTEXITCODE -ne 0) {
        & wsl.exe --install --no-distribution
        if ($LASTEXITCODE -notin 0,3010) { throw 'WSL 安装未完成，请重启电脑后按手动安装第 2 步操作。' }
        $rebootNeeded = $true
    } else {
        & wsl.exe --update
        if ($LASTEXITCODE -notin 0,3010) { throw 'WSL 更新失败，请检查网络并重试 wsl --update。' }
        if ($LASTEXITCODE -eq 3010) { $rebootNeeded = $true }
    }

    # 3. 按架构下载 Docker Desktop 安装包
    $arch = $env:PROCESSOR_ARCHITECTURE
    if ($env:PROCESSOR_ARCHITEW6432) { $arch = $env:PROCESSOR_ARCHITEW6432 }
    switch ($arch) {
        'AMD64' { $dlArch = 'amd64'; $fileArch = 'x86_64' }
        'ARM64' { $dlArch = 'arm64'; $fileArch = 'arm64' }
        default { throw "不支持的系统架构：$arch" }
    }

    $installer = Join-Path $env:TEMP ("docker-$fileArch-" + [guid]::NewGuid() + '.exe')
    $url = "https://desktop.docker.com/win/main/$dlArch/Docker%20Desktop%20Installer.exe"
    Write-Step "正在下载 Docker Desktop（$fileArch），请稍候..."
    try {
        Invoke-WebRequest -Uri $url -OutFile $installer -UseBasicParsing
        if ((Get-AuthenticodeSignature -FilePath $installer).Status -ne 'Valid') {
            throw '安装包签名验证失败，已停止。请检查网络或改用手动安装。'
        }
        $p = Start-Process -FilePath $installer -ArgumentList 'install','--quiet','--backend=wsl-2' -Wait -PassThru
        if ($p.ExitCode -notin 0,3010) { throw "安装失败，退出码 $($p.ExitCode)" }
        if ($p.ExitCode -eq 3010) { $rebootNeeded = $true }
    } finally {
        Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue
    }
    if ($rebootNeeded) { Write-Step '请先重启电脑。' }
    Write-Step '请打开 Docker Desktop，按提示完成设置。启动后新开 PowerShell，运行 docker run --rm hello-world 验证。'
}
