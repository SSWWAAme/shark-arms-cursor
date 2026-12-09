param([string]$Archive, [switch]$QuickOnly, [switch]$DownloadOnly)
$ErrorActionPreference = 'Stop'
function Hash-Archive([string]$File) {
    $s = [IO.File]::OpenRead($File)
    $alg = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($alg.ComputeHash($s)).Replace('-','').ToLowerInvariant() } finally { $s.Dispose(); $alg.Dispose() }
}
$name = 'shark-arms-cursor-Windows.zip'
    $expected = '914ffb0ade7c1f174121914e02eb68b002445500ac8ce16de8a13ba3b58c289f'
    $parts = @(
        ,@('shark-arms-cursor-Windows.zip.001','1cb37e7ef99a14167616201b9f94a198547574e88cc9d90640926cd050316983')
        ,@('shark-arms-cursor-Windows.zip.002','e1454d48f1d0835c76ea23ead4b03e9d796c2791f9c7967c0c2bc57dbd4308ab')
        ,@('shark-arms-cursor-Windows.zip.003','81abec0dfd73a23a2e0eab230dc83f6d227c1ef382544f3fb22319d213873de8')
        ,@('shark-arms-cursor-Windows.zip.004','e368eafe4897f0c4cf61d11dfe57ab3aa97b041f6e6fed240f5f9626f2455ca4')
        ,@('shark-arms-cursor-Windows.zip.005','423c12d8e1fac4e7159c1b457fc1f02a7024ca4d11bf85c5b113ee148dbb36e6')
        ,@('shark-arms-cursor-Windows.zip.006','8c9c96c14c1523f252ad7d3124a42645e85d5d29b3f4ee6b23afa5cd84925070')
        ,@('shark-arms-cursor-Windows.zip.007','c2b3cddefa814e3c83c0fa6a5968ae0f3c670bcbc3166794b0a1e024ef5eba2a')
        ,@('shark-arms-cursor-Windows.zip.008','e45f3130bddf008f27b02721df70ef50172df88fc35620fd6bc6c0a6bec36375')
        ,@('shark-arms-cursor-Windows.zip.009','fca76c52e4b55101915bb85eaf60837d9c3442b39fef4d40b335672ebd854e2b')
        ,@('shark-arms-cursor-Windows.zip.010','26d1f40007ab703778a9a7243419c9bcaff06bbae95a56d0f021c32062742447')
        ,@('shark-arms-cursor-Windows.zip.011','af2f3750a13a7547972997af2d04a4bf3ef792c5734758e5695e36f57906d6bc')
        ,@('shark-arms-cursor-Windows.zip.012','d1369406eea12fe467a0036ac3a5318e5e8cde930b28ab30935157215c2194fb')
        ,@('shark-arms-cursor-Windows.zip.013','09405e9de96247315b39214cbdf645e6e38df2e02f19437ffb9f525241113bfb')
    )
if ($QuickOnly) { throw '此主题的快速安装 ZIP 包含在 Windows 文件夹中' }
$cache = Join-Path $env:LOCALAPPDATA 'CursorThemes\Downloads\shark-arms-cursor\v1.1.0'
[void][IO.Directory]::CreateDirectory($cache)
if (!$Archive) {
    $Archive = Join-Path $cache $name
    if (!(Test-Path -LiteralPath $Archive) -or (Hash-Archive $Archive) -ne $expected) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072
        $pieces = @()
        foreach ($part in $parts) {
            $file = Join-Path $cache $part[0]
            if (!(Test-Path -LiteralPath $file) -or (Hash-Archive $file) -ne $part[1]) {
                $download = $file + '.' + [guid]::NewGuid().ToString('N')
                for ($attempt=0; $attempt -lt 4; $attempt++) {
                    try {
                        (New-Object Net.WebClient).DownloadFile(('https://github.com/SSWWAAme/shark-arms-cursor/releases/download/v1.1.0/' + $part[0]), $download)
                        if ((Hash-Archive $download) -ne $part[1]) { throw '分段下载校验失败' }
                        Move-Item -LiteralPath $download -Destination $file -Force
                        break
                    } catch { if ($attempt -eq 3) { throw }; Start-Sleep -Seconds 2 }
                }
            }
            $pieces += $file
        }
        $joined = $Archive + '.' + [guid]::NewGuid().ToString('N')
        $target = [IO.File]::Open($joined,'CreateNew','Write','None')
        try {
            $buf=New-Object byte[] 1048576
            foreach ($file in $pieces) {
                $s=[IO.File]::OpenRead($file)
                try { while (($n=$s.Read($buf,0,$buf.Length)) -gt 0) { $target.Write($buf,0,$n) } } finally { $s.Dispose() }
            }
        } finally { $target.Dispose() }
        if ((Hash-Archive $joined) -ne $expected) { throw '合并后的 ZIP 未通过完整性检查' }
        Move-Item -LiteralPath $joined -Destination $Archive -Force
        foreach ($file in $pieces) { Remove-Item -LiteralPath $file -Force }
    }
}
if ((Hash-Archive $Archive) -ne $expected) { throw '完整包 SHA-256 校验失败' }
if ($QuickOnly -or $DownloadOnly) { Write-Output $Archive; return }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tmp)
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($Archive,$tmp)
    & (Join-Path $tmp 'Windows（需要全部下载本文件夹）\install-windows.ps1')
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force
}
