const Student = require('../models/Student');
const { generateFeeBill } = require('../utils/pdfGenerator');

// Create new student (Admin only)
const createStudent = async (req, res) => {
  try {
    // Only admin can create students
    if (req.user.role !== 'admin') {
      return res.status(403).json({ 
        success: false, 
        error: 'Only admin can create students' 
      });
    }

    const { name, className, totalFees } = req.body;
    
    // Validate input
    if (!name || !className || !totalFees) {
      return res.status(400).json({ 
        success: false, 
        error: 'Please provide all required fields' 
      });
    }
    
    // Generate student ID
    const studentId = 'STU' + Date.now().toString().slice(-8);
    
    const student = new Student({
      studentId,
      name,
      className,
      totalFees: Number(totalFees),
      paidFees: 0,
      pendingFees: Number(totalFees)
    });
    
    await student.save();
    
    res.status(201).json({ success: true, data: student });
  } catch (error) {
    res.status(400).json({ success: false, error: error.message });
  }
};

// Get all students (Admin sees all, Student sees only their own)
const getAllStudents = async (req, res) => {
  try {
    console.log('=== GET ALL STUDENTS ===');
    console.log('User role:', req.user.role);
    console.log('User studentId:', req.user.studentId);
    
    let students;
    
    if (req.user.role === 'admin') {
      // Admin sees all students
      students = await Student.find();
      console.log(`Admin found ${students.length} students`);
    } else {
      // Student role
      if (!req.user.studentId) {
        console.log('Student has no linked studentId, returning empty array');
        return res.status(200).json({ success: true, data: [] });
      }
      
      // Find the specific student
      students = await Student.find({ studentId: req.user.studentId });
      console.log(`Found student:`, students[0]);
    }
    
    res.status(200).json({ success: true, data: students });
  } catch (error) {
    console.error('Error fetching students:', error);
    res.status(400).json({ success: false, error: error.message });
  }
};
// Get student by ID (with permission check)
const getStudentById = async (req, res) => {
  try {
    const student = await Student.findOne({ studentId: req.params.id });
    
    if (!student) {
      return res.status(404).json({ success: false, error: 'Student not found' });
    }
    
    // Check if student has permission to view this record
    if (req.user.role !== 'admin' && req.user.studentId !== req.params.id) {
      return res.status(403).json({ 
        success: false, 
        error: 'You can only view your own record' 
      });
    }
    
    res.status(200).json({ success: true, data: student });
  } catch (error) {
    res.status(400).json({ success: false, error: error.message });
  }
};

// Update student (Admin only)
const updateStudent = async (req, res) => {
  try {
    // Only admin can update students
    if (req.user.role !== 'admin') {
      return res.status(403).json({ 
        success: false, 
        error: 'Only admin can update students' 
      });
    }

    const { id } = req.params;
    const { name, className, totalFees } = req.body;
    
    const student = await Student.findOne({ studentId: id });
    if (!student) {
      return res.status(404).json({ success: false, error: 'Student not found' });
    }
    
    // Update fields
    if (name) student.name = name;
    if (className) student.className = className;
    if (totalFees) {
      const newTotalFees = Number(totalFees);
      student.totalFees = newTotalFees;
      student.pendingFees = newTotalFees - student.paidFees;
    }
    
    await student.save();
    
    res.status(200).json({ success: true, data: student });
  } catch (error) {
    res.status(400).json({ success: false, error: error.message });
  }
};

// Delete student (Admin only)
const deleteStudent = async (req, res) => {
  try {
    // Only admin can delete students
    if (req.user.role !== 'admin') {
      return res.status(403).json({ 
        success: false, 
        error: 'Only admin can delete students' 
      });
    }

    const { id } = req.params;
    
    const student = await Student.findOneAndDelete({ studentId: id });
    if (!student) {
      return res.status(404).json({ success: false, error: 'Student not found' });
    }
    
    res.status(200).json({ success: true, message: 'Student deleted successfully' });
  } catch (error) {
    res.status(400).json({ success: false, error: error.message });
  }
};
// Process fee payment - SIMPLIFIED VERSION FOR TESTING
const payFee = async (req, res) => {
  try {
    const { studentId, amount, paymentMode } = req.body;
    
    console.log('💰 PAYMENT REQUEST RECEIVED:', { studentId, amount, paymentMode });

    // Validate required fields
    if (!studentId || !amount || !paymentMode) {
      return res.status(400).json({ 
        success: false, 
        error: 'Missing required fields' 
      });
    }

    const paymentAmount = Number(amount);
    
    if (isNaN(paymentAmount) || paymentAmount <= 0) {
      return res.status(400).json({ 
        success: false, 
        error: 'Invalid payment amount' 
      });
    }

    // Find the student
    const student = await Student.findOne({ studentId });
    if (!student) {
      return res.status(404).json({ 
        success: false, 
        error: 'Student not found' 
      });
    }

    // Calculate fees
    const currentPaidFees = Number(student.paidFees) || 0;
    const totalFees = Number(student.totalFees) || 0;
    const currentPendingFees = totalFees - currentPaidFees;
    
    if (paymentAmount > currentPendingFees) {
      return res.status(400).json({ 
        success: false, 
        error: `Amount exceeds pending fees. Pending: ₹${currentPendingFees}` 
      });
    }
    
    // Generate receipt number
    const receiptNo = 'RCP' + Date.now().toString().slice(-8);
    
    // Update student fees
    student.paidFees = currentPaidFees + paymentAmount;
    student.pendingFees = totalFees - student.paidFees;
    
    // Add to fee history
    student.feeHistory.push({
      amount: paymentAmount,
      paymentDate: new Date(),
      receiptNo,
      paymentMode,
      paidBy: req.user?.email || 'student'
    });
    
    await student.save();
    
    console.log('✅ PAYMENT SUCCESSFUL!', {
      studentId,
      amount: paymentAmount,
      newPaidFees: student.paidFees,
      receiptNo
    });
    
    // Generate PDF bill
    const payment = {
      amount: paymentAmount,
      receiptNo,
      paymentMode
    };
    
    const pdfBuffer = await generateFeeBill(student, payment);
    
    // Set response headers for PDF download
    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader('Content-Disposition', `attachment; filename=fee_receipt_${receiptNo}.pdf`);
    
    res.send(pdfBuffer);
    
  } catch (error) {
    console.error('❌ PAYMENT ERROR:', error);
    res.status(500).json({ success: false, error: error.message });
  }
};
// Get fee history (with permission check)
const getFeeHistory = async (req, res) => {
  try {
    const studentId = req.params.id;
    
    // Check permission
    if (req.user.role !== 'admin' && req.user.studentId !== studentId) {
      return res.status(403).json({ 
        success: false, 
        error: 'You can only view your own fee history' 
      });
    }
    
    const student = await Student.findOne({ studentId });
    if (!student) {
      return res.status(404).json({ success: false, error: 'Student not found' });
    }
    
    res.status(200).json({ success: true, data: student.feeHistory });
  } catch (error) {
    res.status(400).json({ success: false, error: error.message });
  }
};

module.exports = {
  createStudent,
  getAllStudents,
  getStudentById,
  updateStudent,
  deleteStudent,
  payFee,
  getFeeHistory
};