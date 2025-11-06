const exerciseController = {
  // Log exercise
  logExercise: async (req, res) => {
    try {
      const db = req.app.locals.db; // Get db from app locals
      const { 
        user_id, 
        activity_description, 
        activity_type, 
        duration_minutes, 
        calories_burned, 
        distance_km, 
        carbon_saved_kg 
      } = req.body;
      
      const result = await db.run(
        `INSERT INTO exercise_logs 
         (user_id, activity_description, activity_type, duration_minutes, calories_burned, distance_km, carbon_saved_kg) 
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [user_id, activity_description, activity_type, duration_minutes, calories_burned, distance_km, carbon_saved_kg]
      );

      res.status(201).json({
        success: true,
        message: 'Exercise logged successfully',
        exerciseLogId: result.lastID
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  },

  // Get user's exercise logs
  getUserExerciseLogs: async (req, res) => {
    try {
      const db = req.app.locals.db; // Get db from app locals
      const { user_id } = req.params;
      
      const exerciseLogs = await db.all(
        'SELECT * FROM exercise_logs WHERE user_id = ? ORDER BY logged_at DESC',
        [user_id]
      );

      res.json({
        success: true,
        exerciseLogs
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  },

  // Get environmental impact summary
  getEnvironmentalImpact: async (req, res) => {
    try {
      const db = req.app.locals.db; // Get db from app locals
      const { user_id } = req.params;
      
      const impact = await db.get(
        `SELECT 
          SUM(distance_km) as total_distance,
          SUM(carbon_saved_kg) as total_carbon_saved,
          COUNT(*) as total_activities
         FROM exercise_logs 
         WHERE user_id = ?`,
        [user_id]
      );

      res.json({
        success: true,
        environmental_impact: impact
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }
};

module.exports = exerciseController;