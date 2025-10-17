# Simple Image Optimization Script for JPG files
param(
    [int]$MaxWidth = 800,
    [int]$MaxHeight = 600,
    [int]$Quality = 85
)

Write-Host "Starting image optimization..." -ForegroundColor Green
Write-Host "Max dimensions: ${MaxWidth}x${MaxHeight}, Quality: ${Quality}%" -ForegroundColor Yellow

# Load required assemblies
Add-Type -AssemblyName System.Drawing

function Optimize-Image {
    param($FilePath, $MaxWidth, $MaxHeight, $Quality)
    
    try {
        $originalSize = (Get-Item $FilePath).Length
        
        # Load the image
        $image = [System.Drawing.Image]::FromFile($FilePath)
        $originalWidth = $image.Width
        $originalHeight = $image.Height
        
        # Calculate new dimensions maintaining aspect ratio
        $widthRatio = $MaxWidth / $originalWidth
        $heightRatio = $MaxHeight / $originalHeight
        $ratio = [Math]::Min($widthRatio, $heightRatio)
        
        # Don't upscale images
        if ($ratio -gt 1) { $ratio = 1 }
        
        $newWidth = [int]($originalWidth * $ratio)
        $newHeight = [int]($originalHeight * $ratio)
        
        # Create new bitmap
        $newBitmap = New-Object System.Drawing.Bitmap($newWidth, $newHeight)
        $graphics = [System.Drawing.Graphics]::FromImage($newBitmap)
        $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        
        # Draw resized image
        $graphics.DrawImage($image, 0, 0, $newWidth, $newHeight)
        
        # Set up JPEG encoder
        $jpegEncoder = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
        $encoderParams = New-Object System.Drawing.Imaging.EncoderParameters(1)
        $encoderParams.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, $Quality)
        
        # Save optimized image
        $tempFile = $FilePath + ".tmp"
        $newBitmap.Save($tempFile, $jpegEncoder, $encoderParams)
        
        # Clean up objects
        $graphics.Dispose()
        $newBitmap.Dispose()
        $image.Dispose()
        
        # Replace original with optimized version
        Move-Item $tempFile $FilePath -Force
        
        $newSize = (Get-Item $FilePath).Length
        $savings = $originalSize - $newSize
        $percentSaved = [Math]::Round(($savings / $originalSize) * 100, 1)
        
        Write-Host "Optimized: $(Split-Path $FilePath -Leaf) - $([Math]::Round($originalSize/1KB,1))KB to $([Math]::Round($newSize/1KB,1))KB (${percentSaved}% saved)" -ForegroundColor Green
        
        return $savings
    }
    catch {
        Write-Host "Failed to process: $(Split-Path $FilePath -Leaf) - $($_.Exception.Message)" -ForegroundColor Red
        return 0
    }
}

# Find all JPG files
$jpgFiles = Get-ChildItem -Path "public\images" -Filter "*.jpg" -Recurse
Write-Host "Found $($jpgFiles.Count) JPG files to process" -ForegroundColor Cyan

$totalSavings = 0
$processed = 0

foreach ($file in $jpgFiles) {
    $processed++
    Write-Progress -Activity "Optimizing Images" -Status "Processing $($file.Name)" -PercentComplete (($processed / $jpgFiles.Count) * 100)
    
    $savings = Optimize-Image -FilePath $file.FullName -MaxWidth $MaxWidth -MaxHeight $MaxHeight -Quality $Quality
    $totalSavings += $savings
}

Write-Progress -Activity "Optimizing Images" -Completed

Write-Host "`nOptimization complete!" -ForegroundColor Green
Write-Host "Total files processed: $processed" -ForegroundColor Cyan
Write-Host "Total space saved: $([Math]::Round($totalSavings/1KB, 2)) KB" -ForegroundColor Cyan

if ($totalSavings -gt 1048576) {
    Write-Host "That equals $([Math]::Round($totalSavings/1MB, 2)) MB saved!" -ForegroundColor Green
}