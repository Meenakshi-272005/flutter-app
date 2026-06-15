const jwt = require('jsonwebtoken');

const authMiddleware = (req, res, next) => {
  try {
    const token = req.header('Authorization')?.replace('Bearer ', '');
    
    if (!token) {
      console.log('Auth Middleware - No token provided');
      return res.status(401).json({ 
        success: false, 
        error: 'No token, authorization denied' 
      });
    }

    const decoded = jwt.verify(
      token, 
      process.env.JWT_SECRET || 'your-secret-key-change-in-production'
    );
    
    console.log('Auth Middleware - Decoded token:', {
      userId: decoded.userId,
      email: decoded.email,
      role: decoded.role,
      studentId: decoded.studentId
    });
    
    req.user = decoded;
    next();
  } catch (error) {
    console.error('Auth Middleware Error:', error.message);
    res.status(401).json({ 
      success: false, 
      error: 'Token is not valid' 
    });
  }
};

// Add the authorize function for role-based permissions
const authorize = (...roles) => {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ 
        success: false, 
        error: 'Authentication required' 
      });
    }
    
    if (!roles.includes(req.user.role)) {
      console.log('Authorize - Permission denied:', {
        userRole: req.user.role,
        requiredRoles: roles
      });
      return res.status(403).json({ 
        success: false, 
        error: 'You do not have permission to access this resource' 
      });
    }
    
    console.log('Authorize - Permission granted for role:', req.user.role);
    next();
  };
};

module.exports = { authMiddleware, authorize };