const mongoose = require('mongoose');
const User = require('../models/User');

mongoose.connect('mongodb://127.0.0.1:27017/student_fee_db')
  .then(async () => {
    console.log('✅ MongoDB Connected');
    
    try {
      // Delete ALL existing users
      const deleteResult = await User.deleteMany({});
      console.log(`🗑️  Deleted ${deleteResult.deletedCount} existing users`);
      
      // Create fresh admin user
      const admin = new User({
        name: 'Admin User',
        email: 'admin@example.com',
        password: 'admin123',
        role: 'admin'
      });
      
      await admin.save();
      console.log('✅ Fresh admin user created successfully!');
      console.log('   Email: admin@example.com');
      console.log('   Password: admin123');
      
      // Verify it was saved
      const verifyAdmin = await User.findOne({ email: 'admin@example.com' }).select('-password');
      console.log('\n📋 Verified admin in database:');
      console.log('   Name:', verifyAdmin.name);
      console.log('   Email:', verifyAdmin.email);
      console.log('   Role:', verifyAdmin.role);
      
    } catch (error) {
      console.error('❌ Error:', error);
    }
    
    mongoose.disconnect();
  })
  .catch(err => console.log('❌ Connection Error:', err));