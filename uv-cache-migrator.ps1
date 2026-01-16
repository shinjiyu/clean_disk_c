# UV Cache Migrator - Move Astral UV cache from C drive to another drive
# Author: Cursor AI Assistant
# Version: 1.0.0

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$TargetPath = "E:\uv",
    
    [switch]$SkipMove,
    
    [switch]$Force
)

function Format-FileSize {
    param([long]$Size)
    if ($Size -ge 1GB) { return "{0:N2} GB" -f ($Size / 1GB) }
    elseif ($Size -ge 1MB) { return "{0:N2} MB" -f ($Size / 1MB) }
    elseif ($Size -ge 1KB) { return "{0:N2} KB" -f ($Size / 1KB) }
    else { return "$Size Bytes" }
}

function Get-DirectorySize {
    param([string]$Path)
    if (Test-Path $Path) {
        return (Get-ChildItem $Path -Recurse -File -ErrorAction SilentlyContinue | 
            Measure-Object -Property Length -Sum).Sum
    }
    return 0
}

function Main {
    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Cyan
    Write-Host "        UV Cache Migrator - Save your C drive space" -ForegroundColor Yellow
    Write-Host "        Migrate Astral UV cache to another drive" -ForegroundColor Cyan
    Write-Host "================================================================" -ForegroundColor Cyan
    Write-Host ""

    $SourcePath = "$env:LOCALAPPDATA\uv"
    $CachePath = Join-Path $TargetPath "cache"
    $ToolsPath = Join-Path $TargetPath "tools"
    $BinPath = Join-Path $TargetPath "bin"

    # Step 1: Check source directory
    Write-Host "[1/5] Checking current UV cache..." -ForegroundColor Cyan
    
    $SourceSize = 0
    if (Test-Path $SourcePath) {
        $SourceSize = Get-DirectorySize $SourcePath
        Write-Host "  Found UV cache: $SourcePath" -ForegroundColor Green
        Write-Host "  Current size: $(Format-FileSize $SourceSize)" -ForegroundColor Green
    }
    else {
        Write-Host "  UV cache directory not found: $SourcePath" -ForegroundColor Yellow
        Write-Host "  Will set environment variables for future use" -ForegroundColor Yellow
    }

    # Step 2: Check target disk
    Write-Host ""
    Write-Host "[2/5] Checking target disk space..." -ForegroundColor Cyan
    
    $TargetDrive = Split-Path $TargetPath -Qualifier
    if (-not $TargetDrive) {
        Write-Host "  ERROR: Invalid target path: $TargetPath" -ForegroundColor Red
        return
    }
    
    try {
        $DriveInfo = Get-PSDrive -Name $TargetDrive.TrimEnd(':') -ErrorAction Stop
        $FreeSpace = $DriveInfo.Free
        Write-Host "  $TargetDrive drive free space: $(Format-FileSize $FreeSpace)" -ForegroundColor Green
        
        if ((Test-Path $SourcePath) -and (-not $SkipMove) -and ($FreeSpace -lt $SourceSize)) {
            Write-Host "  ERROR: Not enough space! Need $(Format-FileSize $SourceSize)" -ForegroundColor Red
            return
        }
    }
    catch {
        Write-Host "  ERROR: Cannot access target drive $TargetDrive" -ForegroundColor Red
        return
    }

    # Confirm
    if (-not $Force) {
        Write-Host ""
        Write-Host "Will perform the following operations:" -ForegroundColor Yellow
        Write-Host "  1. Create target directories at: $TargetPath" -ForegroundColor White
        Write-Host "  2. Set environment variables:" -ForegroundColor White
        Write-Host "     - UV_CACHE_DIR = $CachePath" -ForegroundColor Gray
        Write-Host "     - UV_TOOL_DIR = $ToolsPath" -ForegroundColor Gray
        Write-Host "     - UV_TOOL_BIN_DIR = $BinPath" -ForegroundColor Gray
        if (-not $SkipMove -and (Test-Path $SourcePath)) {
            Write-Host "  3. Move existing cache to new location" -ForegroundColor White
            Write-Host "  4. Delete original C drive cache" -ForegroundColor White
        }
        Write-Host ""
        
        $confirm = Read-Host "Confirm? (Y/N)"
        if ($confirm -ne "Y" -and $confirm -ne "y") {
            Write-Host "Operation cancelled" -ForegroundColor Yellow
            return
        }
    }

    # Step 3: Create target directories
    Write-Host ""
    Write-Host "[3/5] Creating target directories..." -ForegroundColor Cyan
    
    try {
        @($CachePath, $ToolsPath, $BinPath) | ForEach-Object {
            if (-not (Test-Path $_)) {
                New-Item -Path $_ -ItemType Directory -Force | Out-Null
                Write-Host "  Created: $_" -ForegroundColor Green
            }
            else {
                Write-Host "  Already exists: $_" -ForegroundColor Gray
            }
        }
    }
    catch {
        Write-Host "  ERROR: Failed to create directories: $_" -ForegroundColor Red
        return
    }

    # Step 4: Set environment variables
    Write-Host ""
    Write-Host "[4/5] Setting environment variables..." -ForegroundColor Cyan
    
    try {
        [Environment]::SetEnvironmentVariable("UV_CACHE_DIR", $CachePath, "User")
        Write-Host "  UV_CACHE_DIR = $CachePath" -ForegroundColor Green
        
        [Environment]::SetEnvironmentVariable("UV_TOOL_DIR", $ToolsPath, "User")
        Write-Host "  UV_TOOL_DIR = $ToolsPath" -ForegroundColor Green
        
        [Environment]::SetEnvironmentVariable("UV_TOOL_BIN_DIR", $BinPath, "User")
        Write-Host "  UV_TOOL_BIN_DIR = $BinPath" -ForegroundColor Green
        
        $env:UV_CACHE_DIR = $CachePath
        $env:UV_TOOL_DIR = $ToolsPath
        $env:UV_TOOL_BIN_DIR = $BinPath
    }
    catch {
        Write-Host "  ERROR: Failed to set environment variables: $_" -ForegroundColor Red
        return
    }

    # Step 5: Move cache
    Write-Host ""
    Write-Host "[5/5] Moving cache data..." -ForegroundColor Cyan
    
    if (-not $SkipMove -and (Test-Path $SourcePath)) {
        Write-Host "  Moving $(Format-FileSize $SourceSize) of data (this may take a few minutes)..." -ForegroundColor Yellow
        
        try {
            # Use robocopy for faster transfer
            $null = robocopy $SourcePath $CachePath /E /MOVE /R:3 /W:1 /NP /NDL /NFL 2>&1
            
            if ($LASTEXITCODE -le 7) {
                Write-Host "  Cache migration completed!" -ForegroundColor Green
                
                if (Test-Path $SourcePath) {
                    Remove-Item $SourcePath -Recurse -Force -ErrorAction SilentlyContinue
                    Write-Host "  Deleted original directory: $SourcePath" -ForegroundColor Green
                }
            }
            else {
                Write-Host "  WARNING: Robocopy exit code: $LASTEXITCODE" -ForegroundColor Yellow
            }
        }
        catch {
            Write-Host "  ERROR: Migration failed: $_" -ForegroundColor Red
            return
        }
    }
    elseif ($SkipMove) {
        Write-Host "  Skipped cache migration (--SkipMove flag)" -ForegroundColor Yellow
    }
    else {
        Write-Host "  No existing cache to move" -ForegroundColor Gray
    }

    # Done
    Write-Host ""
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host "                    Migration Complete!" -ForegroundColor Green
    Write-Host "================================================================" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "New cache locations:" -ForegroundColor Cyan
    Write-Host "  Cache:    $CachePath" -ForegroundColor White
    Write-Host "  Tools:    $ToolsPath" -ForegroundColor White
    Write-Host "  Bin:      $BinPath" -ForegroundColor White
    Write-Host ""
    
    if ($SourceSize -gt 0 -and -not (Test-Path $SourcePath)) {
        Write-Host "Freed $(Format-FileSize $SourceSize) on C drive!" -ForegroundColor Green
        Write-Host ""
    }
    
    Write-Host "IMPORTANT: Please restart your terminal or log out/in" -ForegroundColor Yellow
    Write-Host "           for environment variables to take effect." -ForegroundColor Yellow
    Write-Host ""
    
    Write-Host "Verify (current session):" -ForegroundColor Cyan
    Write-Host "  UV_CACHE_DIR = $env:UV_CACHE_DIR" -ForegroundColor White
    Write-Host "  UV_TOOL_DIR = $env:UV_TOOL_DIR" -ForegroundColor White
    Write-Host "  UV_TOOL_BIN_DIR = $env:UV_TOOL_BIN_DIR" -ForegroundColor White
    Write-Host ""
}

Main
