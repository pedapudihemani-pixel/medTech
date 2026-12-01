const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = 8080;
const WEB_DIR = path.join(__dirname, 'build', 'web');

const MIME_TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.jpeg': 'image/jpeg',
  '.webp': 'image/webp',
  '.gif': 'image/gif',
  '.svg': 'image/svg+xml',
  '.wasm': 'application/wasm',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.woff': 'font/woff',
  '.woff2': 'font/woff2',
  '.ico': 'image/x-icon',
};

function resolvePath(reqPath) {
  // Normalize
  let clean = reqPath.split('?')[0].replace(/^\/+/, '');
  if (!clean || clean === '') clean = 'index.html';

  const candidates = [
    path.join(WEB_DIR, clean),
  ];

  // If path starts with assets/images/, also try assets/assets/images/
  if (clean.startsWith('assets/images/')) {
    candidates.push(path.join(WEB_DIR, 'assets', clean));
  } else if (clean.startsWith('assets/assets/images/')) {
    candidates.push(path.join(WEB_DIR, clean.replace(/^assets\//, '')));
  }

  for (const p of candidates) {
    if (fs.existsSync(p) && fs.statSync(p).isFile()) {
      return p;
    }
  }

  // Check if it's a static file extension (do NOT fallback to index.html for assets)
  const ext = path.extname(clean).toLowerCase();
  if (ext && ext !== '.html') {
    return null; // Return 404 for missing static assets
  }

  // SPA fallback for HTML routes
  const indexPath = path.join(WEB_DIR, 'index.html');
  if (fs.existsSync(indexPath)) {
    return indexPath;
  }

  return null;
}

const server = http.createServer((req, res) => {
  const filePath = resolvePath(req.url);

  if (!filePath) {
    res.writeHead(404, { 'Content-Type': 'text/plain' });
    res.end('404 Not Found');
    return;
  }

  const ext = path.extname(filePath).toLowerCase();
  const contentType = MIME_TYPES[ext] || 'application/octet-stream';

  fs.readFile(filePath, (err, data) => {
    if (err) {
      res.writeHead(500, { 'Content-Type': 'text/plain' });
      res.end('500 Internal Server Error');
      return;
    }
    res.writeHead(200, {
      'Content-Type': contentType,
      'Cache-Control': 'no-cache',
    });
    res.end(data);
  });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`MED TECH Web Server running on http://localhost:${PORT}`);
});
