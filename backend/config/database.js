const sqlite3 = require('sqlite3').verbose();
const { open } = require('sqlite');
const path = require('path');
const fs = require('fs');

const dbPath = path.join(__dirname, '..', 'database', 'ecohealth.db');

// Create database directory if it doesn't exist
const dbDir = path.dirname(dbPath);
if (!fs.existsSync(dbDir)) {
    fs.mkdirSync(dbDir, { recursive: true });
    console.log('📁 Created database directory');
}

async function connectDB() {
    try {
        console.log('🔗 Connecting to database...');
        const db = await open({
            filename: dbPath,
            driver: sqlite3.Database
        });
        
        console.log('✅ Connected to SQLite database');
        return db;
    } catch (error) {
        console.error('❌ Database connection failed:', error.message);
        return null;
    }
}

module.exports = connectDB;