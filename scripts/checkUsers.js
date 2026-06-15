const mongoose = require('mongoose');
const User = require('../models/User');

mongoose.connect('mongodb://127.0.0.1:27017/student_fee_db')
  .then(async () => {
    console.log('MongoDB Connected');
    
    try {
      // Find all users
      const users = await User.find().select('-password');
      console.log('Users in database:', users);
      
      // Specifically check for admin
      const admin = await User.findOne({ email: 'admin@example.com' });
      if (admin) {
        console.log('✅ Admin found:', {
          id: admin._id,
          name: admin.name,
          email: admin.email,
          role: admin.role
        });
      } else {
        console.log('❌ Admin not found! You need to create admin user.');
      }
    } catch (error) {
      console.error('Error:', error);
    }
    
    mongoose.disconnect();
  })
  .catch(err => console.log('Connection Error:', err));