const PDFDocument = require('pdfkit');

const generateFeeBill = (student, payment) => {
  return new Promise((resolve, reject) => {
    try {
      const doc = new PDFDocument({ margin: 50 });
      let buffers = [];
      
      doc.on('data', buffers.push.bind(buffers));
      doc.on('end', () => {
        const pdfData = Buffer.concat(buffers);
        resolve(pdfData);
      });

      // Header
      doc.fontSize(20).text('STUDENT FEE RECEIPT', { align: 'center' });
      doc.moveDown();
      
      // School Info
      doc.fontSize(12).text('ABC International School', { align: 'center' });
      doc.text('123 Education Street, City - 400001', { align: 'center' });
      doc.text('Phone: +91 1234567890 | Email: info@abcschool.edu', { align: 'center' });
      
      doc.moveDown();
      doc.fontSize(14).text('='.repeat(60), { align: 'center' });
      doc.moveDown();

      // Receipt Details
      doc.fontSize(12);
      doc.text(`Receipt No: ${payment.receiptNo}`);
      doc.text(`Date: ${new Date().toLocaleDateString()}`);
      doc.text(`Payment Mode: ${payment.paymentMode}`);
      
      doc.moveDown();
      
      // Student Details
      doc.fontSize(14).text('Student Details:', { underline: true });
      doc.fontSize(12);
      doc.text(`Student ID: ${student.studentId}`);
      doc.text(`Name: ${student.name}`);
      doc.text(`Class: ${student.className}`);
      
      doc.moveDown();
      
      // Fee Details
      doc.fontSize(14).text('Fee Details:', { underline: true });
      doc.fontSize(12);
      doc.text(`Total Fees: ${student.totalFees}`);
      doc.text(`Previous Paid: ${student.paidFees - payment.amount}`);
      doc.text(`Current Payment: ${payment.amount}`);
      doc.text(`Total Paid: ${student.paidFees}`);
      doc.text(`Pending Fees: ${student.pendingFees}`);
      
      doc.moveDown();
      
      // Footer - NO AMOUNT IN WORDS
      doc.fontSize(10).text('This is a computer generated receipt', { align: 'center' });
      doc.text('Thank you for your payment!', { align: 'center' });
      doc.text('Authorized Signature', { align: 'right' });
      
      doc.end();
      
    } catch (error) {
      reject(error);
    }
  });
};

module.exports = { generateFeeBill };