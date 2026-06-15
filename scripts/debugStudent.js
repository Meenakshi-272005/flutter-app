const mongoose = require('mongoose');
const Student = require('../models/Student');

mongoose.connect('mongodb://127.0.0.1:27017/student_fee_db')
  .then(async () => {
    console.log('✅ MongoDB Connected');
    
    try {
      // Check if student exists with the ID
      const studentId = 'STU34985562';
      console.log('Looking for student with ID:', studentId);
      
      const student = await Student.findOne({ studentId });
      
      if (student) {
        console.log('✅ Student FOUND!');
        console.log('Name:', student.name);
        console.log('Class:', student.className);
        console.log('Total Fees:', student.totalFees);
        console.log('Student ID:', student.studentId);
      } else {
        console.log('❌ Student NOT found with ID:', studentId);
        
        // Show all students to see what IDs exist
        console.log('\nAll students in database:');
        const allStudents = await Student.find();
        if (allStudents.length === 0) {
          console.log('No students found in database');
        } else {
          allStudents.forEach(s => {
            console.log(`- ${s.name}: ${s.studentId}`);
          });
        }
      }
      
    } catch (error) {
      console.error('❌ Error:', error);
    }
    
    mongoose.disconnect();
  })
  .catch(err => console.log('❌ Connection Error:', err));