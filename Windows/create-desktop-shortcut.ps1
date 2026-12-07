param(
    [string] $DestinationDirectory = [Environment]::GetFolderPath('DesktopDirectory'),
    [ValidateSet('Auto', 'Client', 'Static')]
    [string] $Mode = 'Auto'
)

$ErrorActionPreference = 'Stop'

try {
    $root = [IO.Path]::GetDirectoryName($MyInvocation.MyCommand.Path)
    if (-not (Test-Path -LiteralPath $DestinationDirectory -PathType Container)) {
        throw '找不到当前用户的桌面文件夹。'
    }

    if ($Mode -eq 'Auto') {
        $windows = Get-ItemProperty -LiteralPath 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
        $architecture = $env:PROCESSOR_ARCHITEW6432
        if (-not $architecture) { $architecture = $env:PROCESSOR_ARCHITECTURE }
        $Mode = 'Static'
        if ([int]$windows.CurrentBuildNumber -ge 10240 -and $architecture -eq 'AMD64') {
            $Mode = 'Client'
        }
    }

    $arguments = ''
    $icon = ""
    if ($Mode -eq 'Client') {
        $entry = 'SharkArmsCursorCenter.exe'
        $target = Join-Path $root $entry
        $workingDirectory = $root
        foreach ($item in @($entry, 'resources\app.asar', 'icudtl.dat', 'locales\zh-CN.pak')) {
            if (-not (Test-Path -LiteralPath (Join-Path $root $item) -PathType Leaf)) {
                throw "缺少 $item。请从完整解压后的 Windows 文件夹里运行。"
            }
        }
        if (-not (Test-Path -LiteralPath (Join-Path $root 'themes\shark-arms-v3\theme.json') -PathType Leaf)) {
            throw '找不到鲨臂子的皮肤文件。请完整解压 Windows 安装包。'
        }
        $icon = "$target,0"
        $description = '打开鲨臂子客户端，应用皮肤、调大小或恢复默认。'
    } else {
        $workingDirectory = Join-Path $root 'Windows7-11-静态安装'
        foreach ($entry in @('install-windows-7-11.cmd', 'restore-default.cmd', 'Arrow.cur')) {
            if (-not (Test-Path -LiteralPath (Join-Path $workingDirectory $entry) -PathType Leaf)) {
                throw "静态安装目录缺少 $entry。请完整解压 Windows 安装包。"
            }
        }
        $target = Join-Path $env:WINDIR 'explorer.exe'
        $icon = "$target,0"
        $arguments = '"' + $workingDirectory + '"'
        $description = '打开鲨臂子静态安装目录，双击 install-windows-7-11.cmd 应用。'
    }

    $linkPath = Join-Path $DestinationDirectory '鲨臂子.lnk'
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($linkPath)
    $shortcut.TargetPath = $target
    $shortcut.Arguments = $arguments
    $shortcut.WorkingDirectory = $workingDirectory
    $shortcut.Description = $description
    $shortcut.IconLocation = $icon
    $shortcut.Save()

    $saved = $shell.CreateShortcut($linkPath)
    if (-not (Test-Path -LiteralPath $linkPath -PathType Leaf) -or $saved.TargetPath -ne $target) {
        throw '快捷方式未正确保存。'
    }
    Write-Host "已创建：$linkPath"
    Write-Host '双击桌面的「鲨臂子」即可打开。'
} catch {
    Write-Host $_.Exception.Message
    exit 1
}
