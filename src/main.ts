import FaceRecognitionAPI from './FaceRecognitionAPI';

const folders = [
	'seagal',
	'moore',
	'peter',
	'leslie'
];

const wildcard = 'eddie'

const faceAPI = new FaceRecognitionAPI();

// Helper function to load image with promise
function loadImage(src: string): Promise<HTMLImageElement> {
	return new Promise((resolve, reject) => {
		const img = new Image();
		img.onload = () => resolve(img);
		img.onerror = () => reject(new Error(`Failed to load image: ${src}`));
		img.src = src;
	});
}

faceAPI.loadModels().then(async () => {

	for (const folder of folders) {

		try {
			// Create array of image loading promises
			const imagePromises: Promise<HTMLImageElement>[] = [];

			for (let i = 1; i <= 5; i++) {
				imagePromises.push(loadImage(`./images/${folder}/${i}.jpg`));
			}

			// Load wildcard image
			imagePromises.push(loadImage(`./images/${wildcard}.jpg`));

			// Wait for all images to load
			const images = await Promise.all(imagePromises);

			// add images to dom
			const container = document.createElement('div');
			container.style.marginBottom = '20px';
			container.style.display = 'grid';
			container.style.gridTemplateColumns = 'repeat(auto-fit, minmax(220px, 1fr))';
			container.style.gap = '15px';
			container.style.padding = '20px';
			container.style.border = '1px solid #ccc';
			container.style.borderRadius = '8px';
			container.style.justifyItems = 'center';
			
			const title = document.createElement('h3');
			title.innerText = `${folder}`;
			title.style.textTransform = 'capitalize';
			title.style.gridColumn = '1 / -1';
			title.style.marginBottom = '10px';
			container.appendChild(title);

			images.forEach((img, index) => {
				const imageContainer = document.createElement('div');
				imageContainer.style.textAlign = 'center';
				
				img.style.width = '100px';
				img.style.height = '100px';
				img.style.objectFit = 'cover';
				img.style.borderRadius = '4px';
				
				const label = document.createElement('p');
				label.style.margin = '5px 0';
				label.style.fontSize = '12px';
				label.innerText = index === 0 ? 'Reference' : `Test ${index}`;
				
				imageContainer.appendChild(img);
				imageContainer.appendChild(label);

				// Add loader for test images (not reference)
				if (index > 0) {
					const loader = document.createElement('div');
					loader.className = 'loader';
					loader.style.width = '16px';
					loader.style.height = '16px';
					loader.style.border = '2px solid #f3f3f3';
					loader.style.borderTop = '2px solid #3498db';
					loader.style.borderRadius = '50%';
					loader.style.animation = 'spin 1s linear infinite';
					loader.style.margin = '5px auto';
					
					imageContainer.appendChild(loader);
				}
				
				container.appendChild(imageContainer);
			});

			// Add CSS animation for loader
			if (!document.querySelector('#loader-style')) {
				const style = document.createElement('style');
				style.id = 'loader-style';
				style.textContent = `
					@keyframes spin {
						0% { transform: rotate(0deg); }
						100% { transform: rotate(360deg); }
					}
				`;
				document.head.appendChild(style);
			}

			document.body.appendChild(container);

			const results = await faceAPI.batchRecognition(images[0], images.slice(1));

			console.log(`Results for folder: ${folder}`, results);

			results.forEach((result, i) => {
				const imageContainer = container.children[i + 2] as HTMLElement; // +2 to skip title and reference image
				
				// Remove loader
				const loader = imageContainer.querySelector('.loader');
				if (loader) {
					loader.remove();
				}
				
				const p = document.createElement('p');
				p.style.fontSize = '11px';
				p.style.margin = '5px 0';
				p.style.wordWrap = 'break-word';
				
				if (result.error) {
					p.innerText = `Error: ${result.error}`;
					p.style.color = 'red';
				} else {
					p.innerText = `Same: ${result.isSamePerson}, Conf: ${result.confidence?.toFixed(1)}%`;
					p.style.color = result.isSamePerson ? 'green' : 'orange';
				}
				imageContainer.appendChild(p);
			});


		} catch (error) {
			console.error(`Error processing folder: ${folder}`, error);
		}
	}

}).catch(error => {
	console.error('Error loading models', error);
});