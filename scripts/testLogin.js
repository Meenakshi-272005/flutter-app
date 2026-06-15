const mongoose = require('mongoose');
const User = require('../models/User');
const bcrypt = require('bcryptjs');

mongoose.connect('mongodb://127.0.0.1:27017/student_fee_db')
  .then(async () => {
    console.log('MongoDB Connected');
    
    try {
      // Find the user
      const user = await User.findOne({ email: 'admin@example.com' });
      
      if (!user) {
        console.log('User not found');
        return;
      }
      
      console.log('User found:', {
        email: user.email,
        role: user.role,
        hashedPassword: user.password
      });
      
      // Test password comparison
      const testPassword = 'admin123';
      const isValid = await user.comparePassword(testPassword);
      console.log('Password valid?', isValid);
      
    } catch (error) {
      console.error('Error:', error);
    }
    
    mongoose.disconnect();
  })
  .catch(err => console.log('Connection Error:', err));