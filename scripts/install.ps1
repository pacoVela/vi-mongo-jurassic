$ErrorActionPreference = "Stop"

$Repo = "pacoVela/vi-mongo-jurassic"
$BinName = "vimongo-jurassic.exe"

function Get-Arch {
    switch ($env:PROCESSOR_ARCHITECTURE) {
        "AMD64" { return "amd64" }
        "ARM64" { return "arm64" }
        default { throw "unsupported arch: $env:PROCESSOR_ARCHITECTURE" }
    }
}

$Arch = Get-Arch

$Version = $env:VIMONGO_JURASSIC_VERSION
if (-not $Version) {
    Write-Host "fetching latest release tag..."
    $Version = (Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest").tag_name
    if (-not $Version) { throw "could not determine latest version" }
}

$Asset = "vimongo-jurassic_windows_$Arch.zip"
$Url = "https://github.com/$Repo/releases/download/$Version/$Asset"

$Dest = if ($env:VIMONGO_JURASSIC_INSTALL_DIR) { $env:VIMONGO_JURASSIC_INSTALL_DIR } else { "$env:LOCALAPPDATA\vimongo-jurassic" }
New-Item -ItemType Directory -Force -Path $Dest | Out-Null

$Tmp = (New-Item -ItemType Directory -Path (Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid()))).FullName
try {
    $ZipPath = Join-Path $Tmp $Asset
    Write-Host "downloading $Asset ($Version)..."
    Invoke-WebRequest -Uri $Url -OutFile $ZipPath

    $Checksums = Join-Path $Tmp "checksums.txt"
    Invoke-WebRequest -Uri "https://github.com/$Repo/releases/download/$Version/checksums.txt" -OutFile $Checksums
    $Digest = (Get-FileHash -Algorithm SHA256 $ZipPath).Hash
    if (-not (Select-String -Path $Checksums -Pattern ("^$Digest\s+" + [regex]::Escape($Asset) + '$') -Quiet)) {
        throw "SHA-256 mismatch for $Asset"
    }

    Write-Host "installing to $Dest..."
    Expand-Archive -Path $ZipPath -DestinationPath "$Tmp/extracted"
    Copy-Item "$Tmp/extracted/$BinName" -Destination $Dest -Force
} finally {
    Remove-Item -Recurse -Force $Tmp
}

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
if (";$UserPath;" -notlike "*;$Dest;*") {
    [Environment]::SetEnvironmentVariable("Path", "$UserPath;$Dest", "User")
    Write-Host "added $Dest to your PATH (restart your terminal to pick it up)"
}

Write-Host ""
Write-Host "installed: $Dest\$BinName ($Version)"
