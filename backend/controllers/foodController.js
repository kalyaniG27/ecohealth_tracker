const foodController = {
  // Log food intake
  logFood: async (req, res) => {
    try {
      const db = req.app.locals.db; // Get db from app locals
      const { user_id, food_description, calories, protein, carbs, fats } = req.body;
      
      const result = await db.run(
        `INSERT INTO food_logs (user_id, food_description, calories, protein, carbs, fats) 
         VALUES (?, ?, ?, ?, ?, ?)`,
        [user_id, food_description, calories, protein, carbs, fats]
      );

      res.status(201).json({
        success: true,
        message: 'Food logged successfully',
        foodLogId: result.lastID
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  },

  // Get user's food logs
  getUserFoodLogs: async (req, res) => {
    try {
      const db = req.app.locals.db; // Get db from app locals
      const { user_id } = req.params;
      
      const foodLogs = await db.all(
        'SELECT * FROM food_logs WHERE user_id = ? ORDER BY logged_at DESC',
        [user_id]
      );

      res.json({
        success: true,
        foodLogs
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  },

  // Get today's food summary
  getTodaySummary: async (req, res) => {
    try {
      const db = req.app.locals.db; // Get db from app locals
      const { user_id } = req.params;
      
      const today = new Date().toISOString().split('T')[0];
      const result = await db.get(
        `SELECT 
          COUNT(*) as total_entries,
          SUM(calories) as total_calories,
          SUM(protein) as total_protein,
          SUM(carbs) as total_carbs,
          SUM(fats) as total_fats
         FROM food_logs 
         WHERE user_id = ? AND DATE(logged_at) = ?`,
        [user_id, today]
      );

      res.json({
        success: true,
        summary: result
      });
    } catch (error) {
      res.status(500).json({ error: error.message });
    }
  }
};

module.exports = foodController;