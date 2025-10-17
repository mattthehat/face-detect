#!/usr/bin/env node

import https from 'https';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const models = [
  // Tiny Face Detector - Lightweight and fast
  {
    name: 'tiny_face_detector_model-shard1',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/tiny_face_detector_model-shard1'
  },
  {
    name: 'tiny_face_detector_model-weights_manifest.json',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/tiny_face_detector_model-weights_manifest.json'
  },
  
  // Face Landmark 68 Point Model
  {
    name: 'face_landmark_68_model-shard1',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/face_landmark_68_model-shard1'
  },
  {
    name: 'face_landmark_68_model-weights_manifest.json',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/face_landmark_68_model-weights_manifest.json'
  },
  
  // Face Recognition Model
  {
    name: 'face_recognition_model-shard1',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/face_recognition_model-shard1'
  },
  {
    name: 'face_recognition_model-shard2',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/face_recognition_model-shard2'
  },
  {
    name: 'face_recognition_model-weights_manifest.json',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/face_recognition_model-weights_manifest.json'
  },
  
  // Face Expression Model
  {
    name: 'face_expression_model-shard1',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/face_expression_model-shard1'
  },
  {
    name: 'face_expression_model-weights_manifest.json',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/face_expression_model-weights_manifest.json'
  },
  
  // Age and Gender Model
  {
    name: 'age_gender_model-shard1',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/age_gender_model-shard1'
  },
  {
    name: 'age_gender_model-weights_manifest.json',
    url: 'https://raw.githubusercontent.com/justadudewhohacks/face-api.js/master/weights/age_gender_model-weights_manifest.json'
  }
];

const modelsDir = path.join(__dirname, 'public', 'models');

// Ensure models directory exists
if (!fs.existsSync(modelsDir)) {
  fs.mkdirSync(modelsDir, { recursive: true });
}

console.log('Downloading face-api.js models...');
console.log(`Models will be saved to: ${modelsDir}`);

let downloaded = 0;

function downloadFile(model) {
  return new Promise((resolve, reject) => {
    const filePath = path.join(modelsDir, model.name);
    
    // Skip if file already exists
    if (fs.existsSync(filePath)) {
      console.log(`✓ ${model.name} already exists, skipping...`);
      resolve();
      return;
    }
    
    const file = fs.createWriteStream(filePath);
    
    https.get(model.url, (response) => {
      if (response.statusCode !== 200) {
        reject(new Error(`Failed to download ${model.name}: ${response.statusCode}`));
        return;
      }
      
      response.pipe(file);
      
      file.on('finish', () => {
        file.close();
        downloaded++;
        console.log(`✓ Downloaded ${model.name} (${downloaded}/${models.length})`);
        resolve();
      });
    }).on('error', (error) => {
      fs.unlink(filePath, () => {}); // Delete the file on error
      reject(error);
    });
  });
}

async function downloadAllModels() {
  try {
    console.log(`Starting download of ${models.length} model files...`);
    
    // Download models in parallel (but limit concurrency)
    const promises = models.map(model => downloadFile(model));
    await Promise.all(promises);
    
    console.log('\n🎉 All models downloaded successfully!');
    console.log('You can now run your face detection application.');
    
  } catch (error) {
    console.error('\n❌ Error downloading models:', error.message);
    console.log('\nYou can try downloading the models manually from:');
    console.log('https://github.com/justadudewhohacks/face-api.js/tree/master/weights');
    process.exit(1);
  }
}

// Start download
downloadAllModels();