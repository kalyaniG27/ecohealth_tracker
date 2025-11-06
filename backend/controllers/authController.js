const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

const authController = {
  // User Registration
  register: async (req, res) => {
    try {
      const db = req.app.locals.db; // Get db from app locals
      const { email, password, name, age, weight, height, fitness_goal } = req.body;
      
      console.log('Register attempt for:', email);

      // Check if user exists
      const existingUser = await db.get('SELECT id FROM users WHERE email = ?', [email]);
      if (existingUser) {
        return res.status(400).json({ error: 'User already exists' });
      }

      // Hash password
      const hashedPassword = await bcrypt.hash(password, 10);

      // Insert user
      const result = await db.run(
        `INSERT INTO users (email, password, name, age, weight, height, fitness_goal) 
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [email, hashedPassword, name, age, weight, height, fitness_goal]
      );

      console.log('User registered successfully:', result.lastID);
      
      res.status(201).json({
        success: true,
        message: 'User registered successfully',
        userId: result.lastID
      });
    } catch (error) {
      console.error('Registration error:', error);
      res.status(500).json({ error: error.message });
    }
  },

  // User Login
  login: async (req, res) => {
    try {
      const db = req.app.locals.db; // Get db from app locals
      const { email, password } = req.body;
      
      console.log('Login attempt for:', email);

      // Find user
      const user = await db.get('SELECT * FROM users WHERE email = ?', [email]);
      if (!user) {
        return res.status(400).json({ error: 'Invalid credentials' });
      }

      // Check password
      const validPassword = await bcrypt.compare(password, user.password);
      if (!validPassword) {
        return res.status(400).json({ error: 'Invalid credentials' });
      }

      // Generate token
      const token = jwt.sign(
        { userId: user.id, email: user.email },
        process.env.JWT_SECRET || 'ecohealth_secret_2025',
        { expiresIn: '24h' }
      );

      // Remove password from response
      const { password: _, ...userWithoutPassword } = user;

      res.json({
        success: true,
        token,
        user: userWithoutPassword
      });
    } catch (error) {
      console.error('Login error:', error);
      res.status(500).json({ error: error.message });
    }
  }
};

module.exports = authController;