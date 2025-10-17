# Image Optimization Script
# This script optimizes and resizes JPG images in the public/images folder

param(
    [int]$MaxWidth = 800,
    [int]$MaxHeight = 600,
    [int]$Quality = 85,
    [string]$InputPath = "public/images",
    [switch]$Backup = $true
)

Write-Host "Starting image optimization..." -ForegroundColor Green
Write-Host "Max dimensions: ${MaxWidth}x${MaxHeight}" -ForegroundColor Yellow
Write-Host "Quality: $Quality%" -ForegroundColor Yellow

# Check if ImageMagick is available
$magickAvailable = $false
try {
    $null = Get-Command "magick" -ErrorAction Stop
    $magickAvailable = $true
    Write-Host "ImageMagick found - using for optimization" -ForegroundColor Green
} catch {
    Write-Host "ImageMagick not found - using .NET System.Drawing" -ForegroundColor Yellow
}

# Function to optimize image using ImageMagick
function Optimize-ImageWithMagick {
    param($InputFile, $OutputFile, $MaxWidth, $MaxHeight, $Quality)
    
    $resizeParam = "${MaxWidth}x${MaxHeight}>"
    & magick "$InputFile" -resize $resizeParam -quality $Quality -strip "$OutputFile"
    return $?
}

# Function to optimize image using .NET System.Drawing
function Optimize-ImageWithDotNet {
    param($InputFile, $OutputFile, $MaxWidth, $MaxHeight, $Quality)
    
    Add-Type -AssemblyName System.Drawing
    
    try {
        $image = [System.Drawing.Image]::FromFile($InputFile)
        $originalWidth = $image.Width
        $originalHeight = $image.Height
        
        # Calculate new dimensions while maintaining aspect ratio
        $ratio = [Math]::Min($MaxWidth / $originalWidth, $MaxHeight / $originalHeight)
        if ($ratio -ge 1) { $ratio = 1 }  # Don't upscale
        
        $newWidth = [int]($originalWidth * $ratio)
        $newHeight = [int]($originalHeight * $ratio)
        
        # Create new bitmap with calculated dimensions
        $newImage = New-Object System.Drawing.Bitmap($newWidth, $newHeight)
        $graphics = [System.Drawing.Graphics]::FromImage($newImage)
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
        
        # Draw the resized image
        $graphics.DrawImage($image, 0, 0, $newWidth, $newHeight)
        
        # Set up JPEG encoder with quality setting
        $jpegEncoder = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
        $encoderParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
        $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, $Quality)
        
        # Save the optimized image
        $newImage.Save($OutputFile, $jpegEncoder, $encoderParams)
        
        # Clean up
        $graphics.Dispose()
        $newImage.Dispose()
        $image.Dispose()
        
        return $true
    } catch {
        Write-Error "Error processing ${InputFile}: $_"
        return $false
    }
}

# Function to get file size in KB
function Get-FileSizeKB {
    param($FilePath)
    return [Math]::Round((Get-Item $FilePath).Length / 1KB, 2)
}

# Process all JPG files recursively
$jpgFiles = Get-ChildItem -Path $InputPath -Filter "*.jpg" -Recurse
$totalFiles = $jpgFiles.Count
$processedFiles = 0
$totalSavings = 0

Write-Host "Found $totalFiles JPG files to process" -ForegroundColor Cyan

foreach ($file in $jpgFiles) {
    $processedFiles++
    Write-Progress -Activity "Optimizing Images" -Status "Processing $($file.Name)" -PercentComplete (($processedFiles / $totalFiles) * 100)
    
    $originalSize = Get-FileSizeKB $file.FullName
    $backupPath = $null
    
    # Create backup if requested
    if ($Backup) {
        $backupPath = $file.FullName + ".backup"
        Copy-Item $file.FullName $backupPath
    }
    
    # Optimize the image
    $success = $false
    if ($magickAvailable) {
        $success = Optimize-ImageWithMagick $file.FullName $file.FullName $MaxWidth $MaxHeight $Quality
    } else {
        $success = Optimize-ImageWithDotNet $file.FullName $file.FullName $MaxWidth $MaxHeight $Quality
    }
    
    if ($success) {
        $newSize = Get-FileSizeKB $file.FullName
        $savings = $originalSize - $newSize
        $totalSavings += $savings
        
        $percentReduction = if ($originalSize -gt 0) { [Math]::Round(($savings / $originalSize) * 100, 1) } else { 0 }
        
        Write-Host "✓ $($file.Name): ${originalSize}KB → ${newSize}KB (${percentReduction}% reduction)" -ForegroundColor Green
        
        # Remove backup if optimization was successful and savings are significant
        if ($Backup -and $savings -gt 0) {
            Remove-Item $backupPath -ErrorAction SilentlyContinue
        }
    } else {
        Write-Host "✗ Failed to optimize $($file.Name)" -ForegroundColor Red
        # Restore from backup if optimization failed
        if ($Backup -and $backupPath -and (Test-Path $backupPath)) {
            Copy-Item $backupPath $file.FullName -Force
            Remove-Item $backupPath
        }
    }
}

Write-Progress -Activity "Optimizing Images" -Completed

Write-Host "`nOptimization Complete!" -ForegroundColor Green
Write-Host "Processed: $processedFiles files" -ForegroundColor Cyan
Write-Host "Total space saved: $([Math]::Round($totalSavings, 2)) KB" -ForegroundColor Cyan

if ($totalSavings -gt 1024) {
    Write-Host "That's $([Math]::Round($totalSavings / 1024, 2)) MB saved!" -ForegroundColor Green
}