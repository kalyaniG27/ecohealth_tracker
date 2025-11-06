const express = require('express');
const cors = require('cors');

const app = express();
const PORT = 5000;

// Simple CORS
app.use(cors());

// Simple JSON middleware
app.use(express.json());

// Health endpoint
app.get('/api/health', (req, res) => {
  res.json({ 
    status: 'OK', 
    message: 'Simple backend is running!',
    timestamp: new Date().toISOString()
  });
});

// Test registration endpoint
app.post('/api/auth/register', (req, res) => {
  console.log('Registration attempt:', req.body);
  res.json({ 
    success: true, 
    message: 'User registered successfully (test mode)',
    userId: 999 
  });
});

// Start server
app.listen(PORT, () => {
  console.log('🚀 SIMPLE BACKEND RUNNING');
  console.log(`📍 http://localhost:${PORT}`);
  console.log('❤️  Health: /api/health');
  console.log('👤 Test Register: POST /api/auth/register');
});