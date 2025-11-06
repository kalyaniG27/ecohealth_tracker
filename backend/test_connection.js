const http = require('http');

// Test if backend is responding
function testBackend() {
  const options = {
    hostname: 'localhost',
    port: 5000,
    path: '/api/health',
    method: 'GET'
  };

  const req = http.request(options, (res) => {
    console.log(`✅ Backend responded with status: ${res.statusCode}`);
    let data = '';
    res.on('data', (chunk) => data += chunk);
    res.on('end', () => console.log('Response:', data));
  });

  req.on('error', (error) => {
    console.log('❌ Backend connection failed:', error.message);
  });

  req.end();
}

testBackend();