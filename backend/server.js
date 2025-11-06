const express = require('express');
const cors = require('cors');
const initializeDatabase = require('./database/init');

// Import routes
const authRoutes = require('./routes/authRoutes');
const foodRoutes = require('./routes/foodRoutes');
const exerciseRoutes = require('./routes/exerciseRoutes');

const app = express();
const PORT = 5000;

// CORS Middleware - MUST come before routes
app.use((req, res, next) => {
  // Allow Flutter web origin
  res.header('Access-Control-Allow-Origin', '*');
  res.header('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.header('Access-Control-Allow-Headers', 'Content-Type, Authorization, Content-Length, X-Requested-With');
  
  // Handle preflight
  if (req.method === 'OPTIONS') {
    return res.sendStatus(200);
  }
  
  next();
});

// Additional CORS for express
app.use(cors({
  origin: '*', // Allow all origins for development
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization']
}));

// Middleware
app.use(express.json());

// Log all requests
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path} - Origin: ${req.headers.origin}`);
  next();
});

// Initialize database and start server
async function startServer() {
  try {
    console.log('🚀 Starting EcoHealth Backend Server...');
    
    // Initialize database
    const db = await initializeDatabase();
    
    if (db) {
      app.locals.db = db;
      console.log('✅ Database connected successfully');
      
      // Load routes
      app.use('/api/auth', authRoutes);
      app.use('/api/food', foodRoutes);
      app.use('/api/exercise', exerciseRoutes);
      
      console.log('✅ All routes loaded');
    }

    // Health endpoint
    app.get('/api/health', (req, res) => {
      res.json({ 
        status: 'OK', 
        service: 'EcoHealth Backend',
        database: db ? 'Connected ✅' : 'Not connected',
        cors: 'Enabled for all origins',
        timestamp: new Date().toISOString()
      });
    });

    // Basic info endpoint
    app.get('/', (req, res) => {
      res.json({ 
        message: '🚀 EcoHealth Tracker API is running!',
        database: db ? 'Connected ✅' : 'Not connected',
        cors: 'Enabled for Flutter Web',
        timestamp: new Date().toISOString()
      });
    });

    // Start server
    app.listen(PORT, () => {
      console.log('\n🎉 SERVER STARTED SUCCESSFULLY!');
      console.log(`📍 http://localhost:${PORT}`);
      console.log('❤️  Health: /api/health');
      console.log('🌐 CORS: Enabled for all origins (development only)');
    });

  } catch (error) {
    console.error('❌ Failed to start server:', error);
  }
}

startServer();