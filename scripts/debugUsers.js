const mongoose = require('mongoose');
const User = require('../models/Student_fee_app/backend/models/User');

mongoose.connect('mongodb://127.0.0.1:27017/student_fee_db')
  .then(async () => {
    console.log('✅ MongoDB Connected');
    
    try {
      // Count total users
      const totalUsers = await User.countDocuments();
      console.log(`Total users in database: ${totalUsers}`);
      
      // Get all users (without passwords)
      const users = await User.find().select('-password');
      console.log('\n📋 All users:');
      users.forEach((user, index) => {
        console.log(`${index + 1}. Name: ${user.name}, Email: ${user.email}, Role: ${user.role}`);
      });
      
      // Specifically check for admin
      const admin = await User.findOne({ email: 'admin@example.com' });
      if (admin) {
        console.log('\n✅ Admin user EXISTS in database');
        console.log('   Name:', admin.name);
        console.log('   Email:', admin.email);
        console.log('   Role:', admin.role);
        console.log('   ID:', admin._id);
      } else {
        console.log('\n❌ Admin user NOT found in database');
      }
      
    } catch (error) {
      console.error('❌ Error:', error);
    }
    
    mongoose.disconnect();
  })
  .catch(err => console.log('❌ Connection Error:', err));