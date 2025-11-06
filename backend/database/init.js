const connectDB = require('../config/database');

async function initializeDatabase() {
    console.log('🔄 Starting database initialization...');
    
    const db = await connectDB();
    if (!db) {
        console.log('❌ Cannot initialize - no database connection');
        return null;
    }

    try {
        // Create Users Table
        await db.exec(`
            CREATE TABLE IF NOT EXISTS users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                email TEXT UNIQUE NOT NULL,
                password TEXT NOT NULL,
                name TEXT,
                age INTEGER,
                weight REAL,
                height REAL,
                fitness_goal TEXT,
                created_at DATETIME DEFAULT CURRENT_TIMESTAMP
            )
        `);
        console.log('✅ Users table ready');

        // Create Food Logs Table
        await db.exec(`
            CREATE TABLE IF NOT EXISTS food_logs (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                user_id INTEGER,
                food_description TEXT NOT NULL,
                calories INTEGER,
                protein REAL,
                carbs REAL,
                fats REAL,
                logged_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (user_id) REFERENCES users(id)
            )
        `);
        console.log('✅ Food logs table ready');

        // Create Exercise Logs Table
        await db.exec(`
            CREATE TABLE IF NOT EXISTS exercise_logs (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                user_id INTEGER,
                activity_description TEXT NOT NULL,
                activity_type TEXT,
                duration_minutes INTEGER,
                calories_burned INTEGER,
                distance_km REAL,
                carbon_saved_kg REAL,
                logged_at DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (user_id) REFERENCES users(id)
            )
        `);
        console.log('✅ Exercise logs table ready');

        console.log('🎉 Database initialization completed successfully');
        return db;

    } catch (error) {
        console.error('❌ Database initialization failed:', error.message);
        return null;
    }
}

module.exports = initializeDatabase;