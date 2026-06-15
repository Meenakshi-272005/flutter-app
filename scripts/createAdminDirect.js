const mongoose = require('mongoose');
const User = require('../models/User');
const bcrypt = require('bcryptjs');

mongoose.connect('mongodb://127.0.0.1:27017/student_fee_db')
  .then(async () => {
    console.log('✅ MongoDB Connected');
    
    try {
      // Delete any existing admin
      await User.deleteMany({ email: 'admin@example.com' });
      
      // Hash password manually
      const salt = await bcrypt.genSalt(10);
      const hashedPassword = await bcrypt.hash('admin123', salt);
      
      // Create admin with pre-hashed password
      const admin = new User({
        name: 'Admin User',
        email: 'admin@example.com',
        password: hashedPassword,
        role: 'admin'
      });
      
      await admin.save();
      console.log('✅ Admin created successfully with pre-hashed password!');
      console.log('Email: admin@example.com');
      console.log('Password: admin123');
      
      // Verify login works
      const verifyAdmin = await User.findOne({ email: 'admin@example.com' });
      const testLogin = await bcrypt.compare('admin123', verifyAdmin.password);
      console.log('Login test with bcrypt.compare:', testLogin ? '✅ Works' : '❌ Fails');
      
    } catch (error) {
      console.error('❌ Error:', error);
    }
    
    mongoose.disconnect();
  })
  .catch(err => console.log('❌ Connection Error:', err));