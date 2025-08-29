const http = require('http');
const fs = require('fs');
const path = require('path');

const port = 5000;

// MIME types for different file extensions
const mimeTypes = {
    '.html': 'text/html',
    '.css': 'text/css',
    '.js': 'text/javascript',
    '.jpg': 'image/jpeg',
    '.png': 'image/png',
    '.gif': 'image/gif',
    '.svg': 'image/svg+xml',
    '.json': 'application/json'
};

function injectEnvironmentVariables(html) {
    // Inject Supabase configuration using service role key for contact form
    const configScript = `
    <script>
        window.SUPABASE_CONFIG = {
            url: '${process.env.SUPABASE_URL}',
            key: '${process.env.SUPABASE_SERVICE_ROLE_KEY}'
        };
    </script>
    <!-- Supabase CDN -->
    <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>`;
    
    // Insert before the closing head tag
    return html.replace('</head>', `${configScript}\n</head>`);
}

const server = http.createServer((req, res) => {
    let filePath = '.' + req.url;
    
    // Default to index.html
    if (filePath === './') {
        filePath = './index.html';
    }
    
    const extname = String(path.extname(filePath)).toLowerCase();
    const mimeType = mimeTypes[extname] || 'application/octet-stream';
    
    fs.readFile(filePath, (err, content) => {
        if (err) {
            if (err.code === 'ENOENT') {
                res.writeHead(404, { 'Content-Type': 'text/html' });
                res.end('<h1>404 - File Not Found</h1>', 'utf-8');
            } else {
                res.writeHead(500);
                res.end(`Server Error: ${err.code}`, 'utf-8');
            }
        } else {
            res.writeHead(200, { 'Content-Type': mimeType });
            
            // Inject environment variables for HTML files
            if (extname === '.html') {
                const modifiedContent = injectEnvironmentVariables(content.toString());
                res.end(modifiedContent, 'utf-8');
            } else {
                res.end(content);
            }
        }
    });
});

server.listen(port, '0.0.0.0', () => {
    console.log(`Portfolio server running on http://0.0.0.0:${port}/`);
});