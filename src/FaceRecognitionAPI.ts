/**
 * Face Recognition API Usage Example
 * 
 * This demonstrates how to use the face-api.js library programmatically
 * for face recognition tasks outside of the web interface.
 */

import * as faceapi from 'face-api.js'

class FaceRecognitionAPI {
  private modelsLoaded = false

  /**
   * Initialize and load the required models
   */
  async loadModels(modelPath = '/models') {
    if (this.modelsLoaded) return

    try {
      await Promise.all([
        faceapi.nets.tinyFaceDetector.loadFromUri(modelPath),
        faceapi.nets.faceLandmark68Net.loadFromUri(modelPath),
        faceapi.nets.faceRecognitionNet.loadFromUri(modelPath)
      ])

      this.modelsLoaded = true
      console.log('Face recognition models loaded successfully')
    } catch (error) {
      throw new Error(`Failed to load models: ${error instanceof Error ? error.message : 'Unknown error'}`)
    }
  }

  /**
   * Extract face descriptor from an image
   */
  async extractFaceDescriptor(imageElement: HTMLImageElement | HTMLCanvasElement): Promise<Float32Array | null> {
    if (!this.modelsLoaded) {
      throw new Error('Models not loaded. Call loadModels() first.')
    }

    try {
      const detection = await faceapi
        .detectSingleFace(imageElement, new faceapi.TinyFaceDetectorOptions())
        .withFaceLandmarks()
        .withFaceDescriptor()

      return detection ? detection.descriptor : null
    } catch (error) {
      throw new Error(`Face extraction failed: ${error instanceof Error ? error.message : 'Unknown error'}`)
    }
  }

  /**
   * Compare two face descriptors and return similarity score
   */
  compareFaceDescriptors(descriptor1: Float32Array, descriptor2: Float32Array) {
    const distance = faceapi.euclideanDistance(descriptor1, descriptor2)
    const threshold = 0.6
    const isSamePerson = distance < threshold
    const confidence = Math.max(0, (1 - distance) * 100)

    return {
      distance,
      isSamePerson,
      confidence: Math.round(confidence),
      threshold
    }
  }

  /**
   * Complete face recognition workflow
   */
  async recognizeFaces(image1: HTMLImageElement, image2: HTMLImageElement) {
    const [descriptor1, descriptor2] = await Promise.all([
      this.extractFaceDescriptor(image1),
      this.extractFaceDescriptor(image2)
    ])

    if (!descriptor1) {
      throw new Error('No face detected in first image')
    }

    if (!descriptor2) {
      throw new Error('No face detected in second image')
    }

    return this.compareFaceDescriptors(descriptor1, descriptor2)
  }

  /**
   * Batch face recognition - compare one reference face against multiple candidates
   */
  async batchRecognition(referenceImage: HTMLImageElement, candidateImages: HTMLImageElement[]) {
    const referenceDescriptor = await this.extractFaceDescriptor(referenceImage)
    
    if (!referenceDescriptor) {
      throw new Error('No face detected in reference image')
    }

    const results = []
    
    for (let i = 0; i < candidateImages.length; i++) {
      try {
        const candidateDescriptor = await this.extractFaceDescriptor(candidateImages[i])
        
        if (candidateDescriptor) {
          const comparison = this.compareFaceDescriptors(referenceDescriptor, candidateDescriptor)
          results.push({
            index: i,
            ...comparison
          })
        } else {
          results.push({
            index: i,
            error: 'No face detected',
            isSamePerson: false,
            confidence: 0
          })
        }
      } catch (error) {
        results.push({
          index: i,
          error: error instanceof Error ? error.message : 'Unknown error',
          isSamePerson: false,
          confidence: 0
        })
      }
    }

    return results
  }
}

// Usage Example:
/*
const faceAPI = new FaceRecognitionAPI()

// Initialize
await faceAPI.loadModels()

// Load images
const img1 = document.getElementById('image1') as HTMLImageElement
const img2 = document.getElementById('image2') as HTMLImageElement

// Compare faces
const result = await faceAPI.recognizeFaces(img1, img2)

console.log(`Same person: ${result.isSamePerson}`)
console.log(`Confidence: ${result.confidence}%`)
console.log(`Distance: ${result.distance}`)
*/

export default FaceRecognitionAPI