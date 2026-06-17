$ErrorActionPreference = 'Stop'
$pnpmHome = "$env:USERPROFILE\AppData\Local\pnpm"
if (-not (Test-Path $pnpmHome)) { New-Item -ItemType Directory -Path $pnpmHome -Force | Out-Null }
[Environment]::SetEnvironmentVariable('PNPM_HOME', $pnpmHome, 'User')
$userPath = [Environment]::GetEnvironmentVariable('Path','User')
if ($userPath -notlike "*${pnpmHome}*") { [Environment]::SetEnvironmentVariable('Path', "$userPath;$pnpmHome", 'User') }
Write-Output "PNPM_HOME set to $pnpmHome and added to user Path. You may need to restart terminals to pick up changes."

try {
    if (Get-Command corepack -ErrorAction SilentlyContinue) {
        Write-Output "Enabling Corepack and preparing pnpm..."
        corepack enable
        corepack prepare pnpm@latest --activate
    } else {
        Write-Output "Corepack not found; skipping Corepack steps."
    }

    Write-Output "Running pnpm setup..."
    pnpm setup

    Write-Output "Installing pnpm globally into $pnpmHome..."
    pnpm add -g pnpm

    Write-Output "pnpm version: $(pnpm -v)"
} catch {
    Write-Error "An error occurred: $_"
    exit 1
}
Write-Output "Done. Restart your terminal and verify with 'pnpm -v' and then run 'pnpm install' followed by 'pnpm run dev'."