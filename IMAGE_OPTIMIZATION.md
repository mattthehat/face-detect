# Image Optimization Tools

This project includes PowerShell scripts to optimize and resize JPG images in the `public/images` folder while maintaining JPG format.

## Scripts Available

### 1. `optimize-images-simple.ps1`
Basic optimization script with fixed settings.

**Usage:**
```powershell
.\optimize-images-simple.ps1
```

**Default settings:**
- Max width: 800px
- Max height: 600px  
- Quality: 85%

### 2. `optimize-images-advanced.ps1`
Advanced script with multiple presets and custom options.

**Usage with presets:**
```powershell
# Web optimization (800x600, 85% quality) - Default
.\optimize-images-advanced.ps1 -Preset web

# Mobile optimization (480x360, 80% quality)
.\optimize-images-advanced.ps1 -Preset mobile

# Thumbnail generation (200x150, 75% quality)
.\optimize-images-advanced.ps1 -Preset thumbnail

# High quality (1200x900, 95% quality)
.\optimize-images-advanced.ps1 -Preset high-quality

# Custom settings
.\optimize-images-advanced.ps1 -Preset custom -CustomWidth 1024 -CustomHeight 768 -CustomQuality 90
```

## NPM Script

You can also run optimization using npm:

```bash
npm run optimize-images
```

## What the scripts do:

1. **Resize images** to specified maximum dimensions while maintaining aspect ratio
2. **Compress JPG files** using specified quality settings
3. **Never upscale** images (only downscale if needed)
4. **Preserve JPG format** as requested
5. **Show detailed progress** including file sizes before/after and space saved
6. **Use high-quality resampling** algorithms for best visual results

## Recent Optimization Results

The last optimization run processed 21 JPG files and achieved:
- **Total space saved: 1.15 MB**
- **Average compression: ~50%** 
- **Significant size reductions** on larger files while maintaining visual quality

## Technical Details

- Uses .NET System.Drawing for image processing
- High-quality bicubic interpolation for resizing
- JPEG encoder with configurable quality settings
- Automatic aspect ratio preservation
- Progress reporting and error handling

## File Structure

All images in the following structure are optimized:
```
public/images/
├── eddie.jpg
├── leslie/
│   ├── 1.jpg through 5.jpg
├── moore/
│   ├── 1.jpg through 5.jpg  
├── peter/
│   ├── 1.jpg through 5.jpg
└── seagal/
    ├── 1.jpg through 5.jpg
```

## Requirements

- Windows PowerShell 5.1 or later
- .NET Framework (included with Windows)
- Write permissions to the image files