const mongoose = require('mongoose');
const User = require('../models/User');
const bcrypt = require('bcryptjs');

mongoose.connect('mongodb://127.0.0.1:27017/student_fee_db')
  .then(async () => {
    console.log('✅ MongoDB Connected');
    
    try {
      // Create admin with plain password (it will be hashed by the model)
      const admin = new User({
        name: 'Admin User',
        email: 'admin@example.com',
        password: 'admin123',  // This will be automatically hashed
        role: 'admin'
      });
      
      await admin.save();
      console.log('✅ Admin created successfully!');
      console.log('Email: admin@example.com');
      console.log('Password: admin123');
      
      // Verify the admin was saved
      const savedAdmin = await User.findOne({ email: 'admin@example.com' }).select('-password');
      console.log('Saved admin:', savedAdmin);
      
    } catch (error) {
      console.error('❌ Error:', error);
    }
    
    mongoose.disconnect();
  })
  .catch(err => console.log('❌ Connection Error:', err));