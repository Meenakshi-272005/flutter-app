const mongoose = require('mongoose');

const studentSchema = new mongoose.Schema({
  studentId: {
    type: String,
    required: true,
    unique: true
  },
  name: {
    type: String,
    required: true
  },
  className: {
    type: String,
    required: true
  },
  totalFees: {
    type: Number,
    required: true
  },
  paidFees: {
    type: Number,
    default: 0
  },
  pendingFees: {
    type: Number,
    default: 0
  },
  feeHistory: [{
    amount: Number,
    paymentDate: {
      type: Date,
      default: Date.now
    },
    receiptNo: String,
    paymentMode: String
  }],
  createdAt: {
    type: Date,
    default: Date.now
  }
});

// Update pending fees before saving
studentSchema.pre('save', function(next) {
  // Ensure both are numbers
  const totalFees = Number(this.totalFees) || 0;
  const paidFees = Number(this.paidFees) || 0;
  this.pendingFees = totalFees - paidFees;
  next();
});

module.exports = mongoose.model('Student', studentSchema);