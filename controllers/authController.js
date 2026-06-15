const User = require('../models/User');
const jwt = require('jsonwebtoken');
const { validationResult } = require('express-validator');

// Generate JWT Token - UPDATED to include studentId
const generateToken = (userId, email, name, role, studentId = null) => {
  return jwt.sign(
    { 
      userId, 
      email, 
      name, 
      role, 
      studentId // Make sure this is included!
    },
    process.env.JWT_SECRET || 'your-secret-key-change-in-production',
    { expiresIn: '7d' }
  );
};

// Register new user
exports.register = async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, errors: errors.array() });
    }

    const { name, email, password } = req.body;

    // Check if user already exists
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      return res.status(400).json({ 
        success: false, 
        error: 'User already exists with this email' 
      });
    }

    // Create new user - role defaults to 'student'
    const user = new User({
      name,
      email,
      password
    });

    await user.save();

    // Generate token with studentId (which will be null for new users)
    const token = generateToken(
      user._id, 
      user.email, 
      user.name, 
      user.role, 
      user.studentId
    );

    console.log('Register - User created:', {
      id: user._id,
      email: user.email,
      role: user.role,
      studentId: user.studentId
    });

    res.status(201).json({
      success: true,
      data: {
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          role: user.role,
          studentId: user.studentId
        },
        token
      }
    });
  } catch (error) {
    console.error('Register error:', error);
    res.status(400).json({ success: false, error: error.message });
  }
};

// Login user - UPDATED
exports.login = async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ success: false, errors: errors.array() });
    }

    const { email, password } = req.body;

    const user = await User.findOne({ email });
    if (!user) {
      return res.status(401).json({ 
        success: false, 
        error: 'Invalid email or password' 
      });
    }

    const isPasswordValid = await user.comparePassword(password);
    if (!isPasswordValid) {
      return res.status(401).json({ 
        success: false, 
        error: 'Invalid email or password' 
      });
    }

    // IMPORTANT: Pass the studentId to generateToken
    const token = generateToken(
      user._id, 
      user.email, 
      user.name, 
      user.role, 
      user.studentId // This was missing before!
    );

    console.log('Login - Generated token with studentId:', user.studentId);

    res.json({
      success: true,
      data: {
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          role: user.role,
          studentId: user.studentId
        },
        token
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(400).json({ success: false, error: error.message });
  }
};

// Get current user profile - UPDATED
exports.getProfile = async (req, res) => {
  try {
    const user = await User.findById(req.user.userId).select('-password');
    if (!user) {
      return res.status(404).json({ success: false, error: 'User not found' });
    }
    res.json({ 
      success: true, 
      data: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
        studentId: user.studentId // Make sure this is sent
      } 
    });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(400).json({ success: false, error: error.message });
  }
};