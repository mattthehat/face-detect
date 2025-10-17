# Advanced Image Optimization Script with Presets
param(
    [ValidateSet('web', 'mobile', 'thumbnail', 'high-quality', 'custom')]
    [string]$Preset = 'web',
    [int]$CustomWidth,
    [int]$CustomHeight,
    [int]$CustomQuality,
    [string]$OutputSuffix = ''
)

# Define presets
$presets = @{
    'web' = @{ Width = 800; Height = 600; Quality = 85 }
    'mobile' = @{ Width = 480; Height = 360; Quality = 80 }
    'thumbnail' = @{ Width = 200; Height = 150; Quality = 75 }
    'high-quality' = @{ Width = 1200; Height = 900; Quality = 95 }
    'custom' = @{ Width = $CustomWidth; Height = $CustomHeight; Quality = $CustomQuality }
}

if ($Preset -eq 'custom' -and (-not $CustomWidth -or -not $CustomHeight -or -not $CustomQuality)) {
    Write-Host "Custom preset requires -CustomWidth, -CustomHeight, and -CustomQuality parameters" -ForegroundColor Red
    exit 1
}

$config = $presets[$Preset]
$MaxWidth = $config.Width
$MaxHeight = $config.Height
$Quality = $config.Quality

Write-Host "Using preset: $Preset" -ForegroundColor Green
Write-Host "Dimensions: ${MaxWidth}x${MaxHeight}, Quality: ${Quality}%" -ForegroundColor Yellow

# Load System.Drawing
Add-Type -AssemblyName System.Drawing

function Get-ImageInfo {
    param($FilePath)
    try {
        $image = [System.Drawing.Image]::FromFile($FilePath)
        $info = @{
            Width = $image.Width
            Height = $image.Height
            Size = (Get-Item $FilePath).Length
        }
        $image.Dispose()
        return $info
    }
    catch {
        return $null
    }
}

function Optimize-ImageAdvanced {
    param($FilePath, $MaxWidth, $MaxHeight, $Quality, $OutputSuffix)
    
    try {
        $originalInfo = Get-ImageInfo -FilePath $FilePath
        if (-not $originalInfo) { return 0 }
        
        # Calculate new dimensions
        $widthRatio = $MaxWidth / $originalInfo.Width
        $heightRatio = $MaxHeight / $originalInfo.Height
        $ratio = [Math]::Min($widthRatio, $heightRatio)
        
        # Don't upscale
        if ($ratio -gt 1) { $ratio = 1 }
        
        $newWidth = [int]($originalInfo.Width * $ratio)
        $newHeight = [int]($originalInfo.Height * $ratio)
        
        # Skip if no resizing needed and quality is high
        if ($ratio -eq 1 -and $Quality -ge 90) {
            Write-Host "Skipped: $(Split-Path $FilePath -Leaf) (already optimal)" -ForegroundColor Yellow
            return 0
        }
        
        # Load and resize image
        $image = [System.Drawing.Image]::FromFile($FilePath)
        $newBitmap = New-Object System.Drawing.Bitmap($newWidth, $newHeight)
        $graphics = [System.Drawing.Graphics]::FromImage($newBitmap)
        
        # High-quality resize settings
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
        
        $graphics.DrawImage($image, 0, 0, $newWidth, $newHeight)
        
        # JPEG encoder with quality
        $jpegEncoder = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
        $encoderParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
        $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, $Quality)
        
        # Determine output file path
        if ($OutputSuffix) {
            $dir = Split-Path $FilePath -Parent
            $name = [System.IO.Path]::GetFileNameWithoutExtension($FilePath)
            $ext = [System.IO.Path]::GetExtension($FilePath)
            $outputPath = Join-Path $dir "${name}${OutputSuffix}${ext}"
        } else {
            $outputPath = $FilePath + ".tmp"
        }
        
        # Save optimized image
        $newBitmap.Save($outputPath, $jpegEncoder, $encoderParams)
        
        # Cleanup
        $graphics.Dispose()
        $newBitmap.Dispose()
        $image.Dispose()
        
        # Replace original if no suffix specified
        if (-not $OutputSuffix) {
            Move-Item $outputPath $FilePath -Force
            $outputPath = $FilePath
        }
        
        $newInfo = Get-ImageInfo -FilePath $outputPath
        $savings = $originalInfo.Size - $newInfo.Size
        $percentSaved = [Math]::Round(($savings / $originalInfo.Size) * 100, 1)
        
        $originalDims = "$($originalInfo.Width)x$($originalInfo.Height)"
        $newDims = "$($newInfo.Width)x$($newInfo.Height)"
        $fileName = Split-Path $outputPath -Leaf
        
        Write-Host "✓ $fileName" -ForegroundColor Green
        Write-Host "  Dimensions: $originalDims → $newDims" -ForegroundColor Cyan
        Write-Host "  Size: $([Math]::Round($originalInfo.Size/1KB,1))KB → $([Math]::Round($newInfo.Size/1KB,1))KB (${percentSaved}% saved)" -ForegroundColor Cyan
        
        return $savings
    }
    catch {
        Write-Host "✗ Failed: $(Split-Path $FilePath -Leaf) - $($_.Exception.Message)" -ForegroundColor Red
        return 0
    }
}

# Main processing
Write-Host "`nScanning for JPG files..." -ForegroundColor Cyan
$jpgFiles = Get-ChildItem -Path "public\images" -Filter "*.jpg" -Recurse
Write-Host "Found $($jpgFiles.Count) JPG files`n" -ForegroundColor Cyan

$totalSavings = 0
$processed = 0

foreach ($file in $jpgFiles) {
    $processed++
    Write-Progress -Activity "Optimizing Images ($Preset preset)" -Status "Processing $($file.Name)" -PercentComplete (($processed / $jpgFiles.Count) * 100)
    
    $savings = Optimize-ImageAdvanced -FilePath $file.FullName -MaxWidth $MaxWidth -MaxHeight $MaxHeight -Quality $Quality -OutputSuffix $OutputSuffix
    $totalSavings += $savings
}

Write-Progress -Activity "Optimizing Images" -Completed

Write-Host "`n" + "="*50 -ForegroundColor Green
Write-Host "OPTIMIZATION COMPLETE" -ForegroundColor Green
Write-Host "="*50 -ForegroundColor Green
Write-Host "Preset used: $Preset" -ForegroundColor Yellow
Write-Host "Files processed: $processed" -ForegroundColor Cyan
Write-Host "Total space saved: $([Math]::Round($totalSavings/1KB, 2)) KB" -ForegroundColor Cyan

if ($totalSavings -gt 1048576) {
    Write-Host "Space saved: $([Math]::Round($totalSavings/1MB, 2)) MB" -ForegroundColor Green
}

Write-Host "`nPreset options for future use:" -ForegroundColor Yellow
Write-Host "  .\optimize-images-advanced.ps1 -Preset web          # 800x600, 85% quality" -ForegroundColor Gray
Write-Host "  .\optimize-images-advanced.ps1 -Preset mobile       # 480x360, 80% quality" -ForegroundColor Gray
Write-Host "  .\optimize-images-advanced.ps1 -Preset thumbnail    # 200x150, 75% quality" -ForegroundColor Gray
Write-Host "  .\optimize-images-advanced.ps1 -Preset high-quality # 1200x900, 95% quality" -ForegroundColor Gray