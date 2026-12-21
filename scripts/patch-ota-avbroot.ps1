<#
.SYNOPSIS
  Patch an official GrapheneOS OTA zip with compiled KernelSU-Next + SUSFS kernel images using avbroot (for locked bootloaders).
.DESCRIPTION
  UNTESTED ON LOCKED-BOOTLOADER HARDWARE (CLI-verified against avbroot v3.41.1).
  Always keep OEM Unlocking enabled in Developer Options before locking your bootloader.
  Your private signing keys stay strictly on your own PC.
#>
param(
  [Parameter(Mandatory = $true)]
  [string]$OtaZip,
  [string]$KeyDir = (Join-Path $PSScriptRoot 'avbroot-keys'),
  [string]$OutZip = '',
  [string]$AvbrootExe = ''
)

$ErrorActionPreference = 'Stop'
$dir = $PSScriptRoot

if (-not (Test-Path $OtaZip)) { throw "Official OTA zip not found: $OtaZip" }

if (-not $AvbrootExe) {
  $cmd = Get-Command avbroot -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -First 1
  if ($cmd) {
    $AvbrootExe = $cmd
  } else {
    $localAvb = Join-Path $dir 'avbroot.exe'
    if (Test-Path $localAvb) { $AvbrootExe = $localAvb }
    else { throw "avbroot.exe not found in PATH or $dir. Download avbroot v3.41.1 from https://github.com/chenxiaolong/avbroot/releases/tag/v3.41.1" }
  }
}

New-Item -ItemType Directory -Force -Path $KeyDir | Out-Null
$avbKey  = Join-Path $KeyDir 'avb.key'
$otaKey  = Join-Path $KeyDir 'ota.key'
$otaCert = Join-Path $KeyDir 'ota.crt'
$avbPkmd = Join-Path $KeyDir 'avb_pkmd.bin'

if (-not (Test-Path $avbKey)) {
  Write-Host "Generating new RSA-4096 AVB key in $avbKey (you will be prompted for a passphrase)..."
  & $AvbrootExe key generate-key -t rsa4096 -o $avbKey
  if ($LASTEXITCODE -ne 0) { throw 'avb.key generation failed' }
}
if (-not (Test-Path $avbPkmd)) {
  Write-Host "Exporting AVB public key to $avbPkmd..."
  & $AvbrootExe key encode-avb -k $avbKey -o $avbPkmd
  if ($LASTEXITCODE -ne 0) { throw 'avb_pkmd.bin export failed' }
}
if (-not (Test-Path $otaKey)) {
  Write-Host "Generating new RSA-4096 OTA key in $otaKey (you will be prompted for a passphrase)..."
  & $AvbrootExe key generate-key -t rsa4096 -o $otaKey
  if ($LASTEXITCODE -ne 0) { throw 'ota.key generation failed' }
}
if (-not (Test-Path $otaCert)) {
  Write-Host "Generating OTA certificate in $otaCert..."
  & $AvbrootExe key generate-cert -k $otaKey -o $otaCert
  if ($LASTEXITCODE -ne 0) { throw 'ota.crt generation failed' }
}

if (-not $OutZip) {
  $base = [System.IO.Path]::GetFileNameWithoutExtension($OtaZip)
  $OutZip = Join-Path $dir "$base-ksu-susfs-signed.zip"
}

$argsList = @(
  'ota', 'patch',
  '--input', $OtaZip,
  '--output', $OutZip,
  '--rootless',
  '--key-avb', $avbKey,
  '--key-ota', $otaKey,
  '--cert-ota', $otaCert
)

$replaced = @()
foreach ($p in @('boot', 'dtbo', 'vendor_kernel_boot', 'system_dlkm', 'vendor_dlkm')) {
  $img = Join-Path $dir "$p.img"
  if (Test-Path $img) {
    $argsList += @('--replace', $p, $img)
    $replaced += $p
  }
}

if ($replaced.Count -eq 0) {
  throw "No kernel .img files found in $dir. Run this script from the extracted <device>-ksu-susfs-images folder."
}

Write-Host "Patching OTA with partitions: $($replaced -join ', ')"
& $AvbrootExe @argsList
if ($LASTEXITCODE -ne 0) { throw 'avbroot ota patch failed' }

Write-Host "Verifying patched OTA signatures..."
& $AvbrootExe ota verify --input $OutZip --public-key-avb $avbPkmd --cert-ota $otaCert
if ($LASTEXITCODE -ne 0) { throw 'avbroot ota verify failed' }

Write-Host ""
Write-Host "SUCCESS! Signed OTA ready:"
Write-Host "  OTA zip : $OutZip"
Write-Host "  AVB key : $avbPkmd"
Write-Host "Next steps:"
Write-Host "  1. Sideload $OutZip in Recovery (adb sideload ...)"
Write-Host "  2. On first locked setup only: fastboot flash avb_custom_key $avbPkmd"
Write-Host "  3. Keep OEM Unlocking enabled as a safety net."
