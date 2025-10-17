#!/usr/bin/env node

import https from 'https';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

// Example face images for testing (using placeholder images)
const exampleImages = [
  {
    name: 'person1a.jpg',
    url: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=300&h=300&fit=crop&crop=face'
  },
  {
    name: 'person1b.jpg', 
    url: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=300&h=300&fit=crop&crop=face&sat=-100'
  },
  {
    name: 'person2a.jpg',
    url: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=300&h=300&fit=crop&crop=face'
  },
  {
    name: 'person2b.jpg',
    url: 'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=300&h=300&fit=crop&crop=face&sat=-100'
  },
  {
    name: 'person3a.jpg',
    url: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=300&h=300&fit=crop&crop=face'
  },
  {
    name: 'person3b.jpg',
    url: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=300&h=300&fit=crop&crop=face&sat=-100'
  }
];

const examplesDir = path.join(__dirname, 'public', 'examples');

// Ensure examples directory exists
if (!fs.existsSync(examplesDir)) {
  fs.mkdirSync(examplesDir, { recursive: true });
}

console.log('Downloading example images for face recognition testing...');
console.log(`Images will be saved to: ${examplesDir}`);

let downloaded = 0;

function downloadImage(image) {
  return new Promise((resolve, reject) => {
    const filePath = path.join(examplesDir, image.name);
    
    // Skip if file already exists
    if (fs.existsSync(filePath)) {
      console.log(`✓ ${image.name} already exists, skipping...`);
      resolve();
      return;
    }
    
    const file = fs.createWriteStream(filePath);
    
    https.get(image.url, (response) => {
      // Handle redirects
      if (response.statusCode === 301 || response.statusCode === 302) {
        https.get(response.headers.location, (redirectResponse) => {
          if (redirectResponse.statusCode !== 200) {
            reject(new Error(`Failed to download ${image.name}: ${redirectResponse.statusCode}`));
            return;
          }
          
          redirectResponse.pipe(file);
          
          file.on('finish', () => {
            file.close();
            downloaded++;
            console.log(`✓ Downloaded ${image.name} (${downloaded}/${exampleImages.length})`);
            resolve();
          });
        }).on('error', reject);
        return;
      }
      
      if (response.statusCode !== 200) {
        reject(new Error(`Failed to download ${image.name}: ${response.statusCode}`));
        return;
      }
      
      response.pipe(file);
      
      file.on('finish', () => {
        file.close();
        downloaded++;
        console.log(`✓ Downloaded ${image.name} (${downloaded}/${exampleImages.length})`);
        resolve();
      });
    }).on('error', (error) => {
      fs.unlink(filePath, () => {}); // Delete the file on error
      reject(error);
    });
  });
}

async function downloadAllImages() {
  try {
    console.log(`Starting download of ${exampleImages.length} example images...`);
    
    // Download images in sequence to avoid rate limiting
    for (const image of exampleImages) {
      await downloadImage(image);
      // Small delay between downloads
      await new Promise(resolve => setTimeout(resolve, 500));
    }
    
    console.log('\n🎉 All example images downloaded successfully!');
    console.log('You can now test face recognition with these images.');
    
  } catch (error) {
    console.error('\n❌ Error downloading images:', error.message);
    console.log('\nNote: You can still test with your own images.');
  }
}

// Start download
downloadAllImages();