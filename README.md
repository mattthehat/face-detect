# Face Recognition POC

A browser-based proof of concept for face recognition using [face-api.js](https://github.com/justadudewhohacks/face-api.js). This application compares two images to determine if they show the same person with confidence scoring.

## Features

- 🔍 **Face Recognition** - Compare two images to identify if they show the same person
- 📊 **Confidence Scoring** - Get percentage confidence in the match result
- 🎯 **Face Detection** - Automatic face detection with bounding boxes
- 📍 **Landmark Detection** - 68-point facial landmark visualization
- 📏 **Euclidean Distance** - Mathematical similarity measurement
- 📱 **Responsive Design** - Works on desktop and mobile devices
- 🖱️ **Drag & Drop** - Easy image upload with drag and drop support
- 🖼️ **Image Optimization** - Built-in tools to optimize and resize images for better performance

## Tech Stack

- **TypeScript** - Type-safe development
- **Vite** - Fast build tool and dev server
- **face-api.js** - Machine learning models for face detection
- **HTML5 Canvas** - For drawing detection overlays
- **WebRTC** - Camera access for real-time detection

## Prerequisites

- Node.js (v14 or higher)
- Modern web browser with camera support
- Internet connection (for downloading AI models)

## Setup Instructions

1. **Install dependencies:**
   ```bash
   npm install
   ```

2. **Download AI models:**
   ```bash
   npm run download-models
   ```
   This will download all necessary face-api.js models (~15MB total) to the `public/models` directory.

3. **(Optional) Optimize images:**
   ```bash
   npm run optimize-images
   ```
   This will optimize and resize all JPG images in the `public/images` folder for better web performance.

4. **Start the development server:**
   ```bash
   npm run dev
   ```

4. **Open your browser** and navigate to `http://localhost:5173`

5. **Grant camera permissions** when prompted by your browser

## Usage

### Step-by-Step Face Recognition

1. **Upload Reference Image**
   - Click or drag and drop your first image
   - The system will detect and highlight the face
   - Proceed to step 2 once processing is complete

2. **Upload Comparison Image**
   - Upload the second image you want to compare
   - The system will detect the face and compare it to the reference

3. **View Results**
   - See the confidence score and match determination
   - Review detailed analysis including Euclidean distance
   - Use "Try Again" to test with new images

### Understanding the Results

- **Green boxes**: Face detection boundaries with confidence scores
- **Red dots**: 68 facial landmark points for precise face mapping
- **Confidence Score**: Percentage indicating how likely the faces match
- **Euclidean Distance**: Mathematical measure of facial feature similarity (lower = more similar)
- **Threshold**: 0.6 distance threshold determines same/different person classification

### Recognition Accuracy

- **90%+ confidence**: Very high likelihood of same person
- **70-90% confidence**: High likelihood of same person
- **50-70% confidence**: Moderate likelihood - consider lighting, angle, age differences
- **Below 50%**: Likely different people or poor image quality

## Model Information

This POC uses several pre-trained models from face-api.js:

- **Tiny Face Detector** (~190KB): Fast, lightweight face detection optimized for real-time performance
- **68 Point Face Landmarks** (~350KB): Precise facial feature point detection for accurate face mapping
- **Face Recognition Model** (~6.2MB): Deep learning model that extracts 128-dimensional face descriptors for comparison

## How Face Recognition Works

1. **Face Detection**: Locates faces in both images using bounding boxes
2. **Landmark Detection**: Maps 68 key facial points for precise alignment
3. **Feature Extraction**: Generates a 128-dimensional vector representing unique facial characteristics
4. **Similarity Calculation**: Computes Euclidean distance between the two feature vectors
5. **Threshold Comparison**: Determines if faces match based on distance threshold (0.6)

## Testing Examples

To test the face recognition system effectively:

### Same Person Examples:
- Use photos of the same person taken at different times
- Different lighting conditions (indoor vs outdoor)
- Different angles (front-facing vs profile)
- Different expressions (smiling vs neutral)
- Different ages (recent photo vs older photo)

### Different Person Examples:
- Use photos of different people with similar features
- Same gender and approximate age for challenging tests
- Different ethnicities to test model robustness

## Performance Characteristics

- **Processing Time**: ~200-500ms per image on modern devices
- **Accuracy**: ~99.38% on LFW (Labeled Faces in the Wild) benchmark
- **Optimal Image Size**: 400x400 to 600x600 pixels for best balance of speed and accuracy
- **Lighting**: Works best with even lighting, struggles with extreme shadows
- **Angles**: Best with front-facing photos, reduced accuracy with extreme profile views

## Browser Compatibility

- Chrome 61+
- Firefox 60+
- Safari 11+
- Edge 79+

## Privacy

- All processing happens locally in the browser
- No data is sent to external servers
- Camera access is only used for real-time detection
- Uploaded images are processed locally and not stored

## Customization

### Adjusting Detection Parameters

Edit `src/main.ts` to modify detection settings:

```typescript
const options = new faceapi.TinyFaceDetectorOptions({ 
  inputSize: 416,        // 128, 160, 224, 320, 416, 512, 608
  scoreThreshold: 0.5    // Minimum confidence (0.0 - 1.0)
})
```

### Adding More Models

To use different detection models, modify the model loading in `loadModels()`:

```typescript
// For SSD MobileNet V1 (slower but more accurate)
await faceapi.nets.ssdMobilenetv1.loadFromUri(modelPath)

// For MTCNN (configurable, experimental)
await faceapi.nets.mtcnn.loadFromUri(modelPath)
```

## Troubleshooting

### Models Not Loading
- Ensure models are downloaded: `npm run download-models`
- Check browser console for error messages
- Verify model files exist in `public/models/`
- Check network connectivity for model downloads

### Face Detection Issues
- Ensure images contain clear, visible faces
- Try images with better lighting and front-facing angles
- Check that faces are not too small in the image
- Avoid images with multiple faces (system uses single face detection)

### Low Confidence Scores
- Use higher quality images with good lighting
- Ensure faces are clearly visible and not obscured
- Try images where the person is looking directly at camera
- Consider age differences - significant aging may affect accuracy

### Performance Issues
- Use smaller image files (under 2MB recommended)
- Ensure browser has sufficient memory available
- Close other resource-intensive browser tabs
- Try refreshing the page if models seem slow to load

## Building for Production

```bash
npm run build
```

The built files will be in the `dist/` directory, ready for deployment to any static hosting service.

## License

This project is open source and available under the MIT License.

## Credits

- [face-api.js](https://github.com/justadudewhohacks/face-api.js) by Vincent Mühler
- [TensorFlow.js](https://www.tensorflow.org/js) for the underlying ML framework