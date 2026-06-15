const mongoose = require('mongoose');
const Student = require('../models/Student');

mongoose.connect('mongodb://127.0.0.1:27017/student_fee_db')
  .then(async () => {
    console.log('MongoDB Connected');
    
    try {
      const students = await Student.find();
      
      for (let student of students) {
        // Fix any corrupted data
        student.totalFees = Number(student.totalFees) || 0;
        student.paidFees = Number(student.paidFees) || 0;
        
        // Recalculate properly
        student.pendingFees = student.totalFees - student.paidFees;
        
        // Fix fee history if needed
        if (student.feeHistory && student.feeHistory.length > 0) {
          student.feeHistory = student.feeHistory.map(history => ({
            ...history,
            amount: Number(history.amount) || 0
          }));
          
          // Recalculate total paid fees from history
          const totalFromHistory = student.feeHistory.reduce((sum, h) => sum + (Number(h.amount) || 0), 0);
          student.paidFees = totalFromHistory;
          student.pendingFees = student.totalFees - student.paidFees;
        }
        
        await student.save();
        console.log(`Fixed student: ${student.name} - Paid: ${student.paidFees}, Pending: ${student.pendingFees}`);
      }
      
      console.log('All students fixed successfully');
    } catch (error) {
      console.error('Error fixing students:', error);
    }
    
    mongoose.disconnect();
  })
  .catch(err => console.log('MongoDB Connection Error:', err));