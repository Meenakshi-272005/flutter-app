const express = require('express');
const router = express.Router();
const User = require('../models/User');
const Student = require('../models/Student');
const { authMiddleware, authorize } = require('../middleware/auth');

// Get all users (admin only)
router.get('/', authMiddleware, authorize('admin'), async (req, res) => {
  try {
    const users = await User.find().select('-password');
    res.json({ success: true, data: users });
  } catch (error) {
    res.status(400).json({ success: false, error: error.message });
  }
});

// Get all unlinked users (users with no studentId)
router.get('/unlinked', authMiddleware, authorize('admin'), async (req, res) => {
  try {
    // Find all users with role 'student' and no studentId
    const unlinkedUsers = await User.find({ 
      role: 'student',
      studentId: null 
    }).select('-password');
    
    console.log(`Found ${unlinkedUsers.length} unlinked users`);
    
    res.json({ 
      success: true, 
      data: unlinkedUsers 
    });
  } catch (error) {
    console.error('Error fetching unlinked users:', error);
    res.status(400).json({ success: false, error: error.message });
  }
});

// Link student to user
router.post('/link-student', authMiddleware, authorize('admin'), async (req, res) => {
  try {
    const { studentId, userEmail } = req.body;
    
    console.log(`Linking student ${studentId} to user ${userEmail}`);

    // Check if student exists
    const student = await Student.findOne({ studentId });
    if (!student) {
      return res.status(404).json({ 
        success: false, 
        error: 'Student not found' 
      });
    }

    // Find the user by email
    const user = await User.findOne({ email: userEmail });
    if (!user) {
      return res.status(404).json({ 
        success: false, 
        error: 'User not found' 
      });
    }

    // Check if student is already linked to another user
    const existingUser = await User.findOne({ studentId });
    if (existingUser && existingUser._id.toString() !== user._id.toString()) {
      return res.status(400).json({ 
        success: false, 
        error: 'This student is already linked to another user' 
      });
    }

    // Update user with studentId
    user.studentId = studentId;
    await user.save();

    console.log(`✅ Student ${studentId} linked to user ${userEmail}`);

    res.json({ 
      success: true, 
      data: user,
      message: 'Student linked successfully' 
    });
  } catch (error) {
    console.error('Error linking student:', error);
    res.status(400).json({ success: false, error: error.message });
  }
});

// Unlink student from user
router.post('/unlink-student', authMiddleware, authorize('admin'), async (req, res) => {
  try {
    const { userId } = req.body;

    const user = await User.findByIdAndUpdate(
      userId,
      { studentId: null },
      { new: true }
    ).select('-password');

    res.json({ 
      success: true, 
      data: user,
      message: 'Student unlinked successfully' 
    });
  } catch (error) {
    res.status(400).json({ success: false, error: error.message });
  }
});

module.exports = router;