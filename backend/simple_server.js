const express = require('express');
const cors = require('cors');

const app = express();
const PORT = 5000;

// Middleware
app.use(cors());
app.use(express.json());

// Simple health endpoint
app.get('/api/health', (req, res) => {
  res.json({ 
    status: 'OK', 
    message: 'Server is running without database',
    timestamp: new Date().toISOString()
  });
});

// Simple test endpoint
app.get('/api/test', (req, res) => {
  res.json({ 
    success: true,
    message: 'Basic API is working!'
  });
});

// Test POST endpoint
app.post('/api/test-register', (req, res) => {
  res.json({ 
    success: true,
    message: 'POST request received',
    data: req.body
  });
});

// Start server
app.listen(PORT, () => {
  console.log('🚀 SIMPLE SERVER RUNNING');
  console.log('📍 http://localhost:5000');
  console.log('❤️  Health: /api/health');
  console.log('🧪 Test: /api/test');
  console.log('📝 Test POST: /api/test-register');
});