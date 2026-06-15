const express = require('express');
const router = express.Router();
const feeController = require('../controllers/feeController');
const { authMiddleware } = require('../middleware/auth');

// All fee routes require authentication
router.use(authMiddleware);

// Student routes - Any authenticated user can access
router.post('/students', feeController.createStudent);
router.get('/students', feeController.getAllStudents);
router.get('/students/:id', feeController.getStudentById);
router.put('/students/:id', feeController.updateStudent);
router.delete('/students/:id', feeController.deleteStudent);

// Fee payment routes
router.post('/pay', feeController.payFee);
router.get('/history/:id', feeController.getFeeHistory);

// Test route
router.get('/test', (req, res) => {
  res.json({ 
    message: 'Fee routes are working',
    user: req.user 
  });
});

module.exports = router;