// Reproducibly extract the nine unchanged reference orthographic projections.
// Usage: node tool/import_panoramic_atlas.cjs path/to/Panoramic-Horizon.html
const fs = require('node:fs');
const html = fs.readFileSync(process.argv[2], 'utf8');
const atlas = JSON.parse(html.match(/const atlas=(.+);/)[1]);
const names = ['Auckland','Buenos Aires','Cairo','London','New York','Singapore','Sydney','Tokyo','Vancouver'];
require('node:assert/strict').deepEqual(Object.keys(atlas).sort(), names);
fs.writeFileSync('assets/panoramic/atlas.json', JSON.stringify(atlas));
console.log('Extracted all nine unchanged world/grid/local projections.');
