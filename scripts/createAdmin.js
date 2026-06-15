const mongoose = require('mongoose');
const User = require('../models/User');
const bcrypt = require('bcryptjs');

mongoose.connect('mongodb://127.0.0.1:27017/student_fee_db')
  .then(async () => {
    console.log('MongoDB Connected');
    
    try {
      // Check if admin already exists
      const existingAdmin = await User.findOne({ email: 'admin@example.com' });
      
      if (existingAdmin) {
        console.log('Admin already exists:', existingAdmin.email);
      } else {
        // Create admin user
        const admin = new User({
          name: 'Admin User',
          email: 'admin@example.com',
          password: 'admin123', // This will be hashed by the pre-save hook
          role: 'admin'
        });
        
        await admin.save();
        console.log('✅ Admin user created successfully!');
      }
      
      // Verify the admin was created
      const verifyAdmin = await User.findOne({ email: 'admin@example.com' }).select('-password');
      console.log('Verified admin:', verifyAdmin);
      
    } catch (error) {
      console.error('Error:', error);
    }
    
    mongoose.disconnect();
  })
  .catch(err => console.log('Connection Error:', err));