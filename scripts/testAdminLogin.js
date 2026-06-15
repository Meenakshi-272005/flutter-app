const mongoose = require('mongoose');
const User = require('../models/User');

mongoose.connect('mongodb://127.0.0.1:27017/student_fee_db')
  .then(async () => {
    console.log('✅ MongoDB Connected');
    
    try {
      // Find the admin
      const admin = await User.findOne({ email: 'admin@example.com' });
      
      if (!admin) {
        console.log('❌ Admin not found');
        return;
      }
      
      console.log('✅ Admin found:');
      console.log('Name:', admin.name);
      console.log('Email:', admin.email);
      console.log('Role:', admin.role);
      console.log('Hashed Password:', admin.password);
      
      // Test password comparison
      const testPassword = 'admin123';
      const isValid = await admin.comparePassword(testPassword);
      console.log('Password "admin123" is valid?', isValid);
      
      if (isValid) {
        console.log('✅ Login would be successful!');
      } else {
        console.log('❌ Login would fail - password mismatch');
      }
      
    } catch (error) {
      console.error('❌ Error:', error);
    }
    
    mongoose.disconnect();
  })
  .catch(err => console.log('❌ Connection Error:', err));