import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_filex/open_filex.dart';

class PdfGenerator {
  static Future<Uint8List> generateFeeReceipt(
    Map<String, dynamic> student,
    Map<String, dynamic> payment,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'STUDENT FEE RECEIPT',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'ABC International School',
                      style: pw.TextStyle(fontSize: 16),
                    ),
                    pw.Text(
                      '123 Education Street, City - 400001',
                      style: pw.TextStyle(fontSize: 12),
                    ),
                    pw.Text(
                      'Phone: +91 1234567890 | Email: info@abcschool.edu',
                      style: pw.TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              
              // Receipt Details
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Receipt No: ${payment['receiptNo'] ?? 'N/A'}',
                    style: pw.TextStyle(fontSize: 12),
                  ),
                  pw.Text(
                    'Date: ${DateTime.now().toString().split(' ')[0]}',
                    style: pw.TextStyle(fontSize: 12),
                  ),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Payment Mode: ${payment['paymentMode'] ?? 'N/A'}',
                style: pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 20),
              
              // Student Details
              pw.Text(
                'Student Details:',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Student ID', student['studentId'] ?? ''),
                    _buildDetailRow('Name', student['name'] ?? ''),
                    _buildDetailRow('Class', student['className'] ?? ''),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Fee Details
              pw.Text(
                'Fee Details:',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey),
                ),
                child: pw.Column(
                  children: [
                    _buildDetailRow('Total Fees', '₹${student['totalFees']?.toStringAsFixed(2) ?? '0'}'),
                    _buildDetailRow('Previous Paid', '₹${((student['paidFees'] ?? 0) - (payment['amount'] ?? 0)).toStringAsFixed(2)}'),
                    _buildDetailRow('Current Payment', '₹${payment['amount']?.toStringAsFixed(2) ?? '0'}'),
                    pw.Divider(),
                    _buildDetailRow('Total Paid', '₹${student['paidFees']?.toStringAsFixed(2) ?? '0'}'),
                    _buildDetailRow('Pending Fees', '₹${student['pendingFees']?.toStringAsFixed(2) ?? '0'}'),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Footer - NO AMOUNT IN WORDS SECTION
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'This is a computer generated receipt',
                      style: pw.TextStyle(fontSize: 10),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Thank you for your payment!',
                      style: pw.TextStyle(fontSize: 12),
                    ),
                    pw.SizedBox(height: 20),
                    pw.Align(
                      alignment: pw.Alignment.centerRight,
                      child: pw.Text(
                        'Authorized Signature',
                        style: pw.TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildDetailRow(String label, String value) {
    return pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              label,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.Text(':  '),
          pw.Text(value),
        ],
      ),
    );
  }

  static Future<void> savePdf(Uint8List bytes, String fileName, BuildContext context) async {
    try {
      String? savedPath;
      String saveLocation = '';
      
      debugPrint('📄 Saving PDF: $fileName, Size: ${bytes.length} bytes');
      
      // Try to save to Downloads folder
      if (Platform.isAndroid) {
        var status = await Permission.storage.status;
        if (!status.isGranted) {
          status = await Permission.storage.request();
        }
        
        if (status.isGranted) {
          final downloadsDir = Directory('/storage/emulated/0/Download');
          if (await downloadsDir.exists()) {
            final file = File('${downloadsDir.path}/$fileName');
            await file.writeAsBytes(bytes);
            savedPath = file.path;
            saveLocation = 'Downloads folder';
            debugPrint('✅ Saved to Downloads: ${file.path}');
          }
        }
      }
      
      // Fallback to app documents
      if (savedPath == null) {
        final appDocDir = await getApplicationDocumentsDirectory();
        final appDocFile = File('${appDocDir.path}/$fileName');
        await appDocFile.writeAsBytes(bytes);
        savedPath = appDocFile.path;
        saveLocation = 'App Documents folder';
        debugPrint('✅ Saved to App Docs: ${appDocFile.path}');
      }
      
      // Show dialog
      if (context.mounted && savedPath != null) {
        _showReceiptDialog(context, savedPath, fileName, saveLocation);
      }
      
    } catch (e) {
      debugPrint('❌ Error saving PDF: $e');
      try {
        await Printing.sharePdf(bytes: bytes, filename: fileName);
        if (context.mounted) _showShareDialog(context);
      } catch (shareError) {
        debugPrint('❌ Share failed: $shareError');
        if (context.mounted) _showErrorDialog(context);
      }
    }
  }

  static void _showReceiptDialog(BuildContext context, String filePath, String fileName, String location) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('✅ Receipt Generated', style: TextStyle(color: Colors.green)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Your receipt has been saved!', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('📍 File Location:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    SelectableText(filePath, style: const TextStyle(fontSize: 11)),
                    const SizedBox(height: 8),
                    Text('Saved to: $location', style: const TextStyle(fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Close')),
          ElevatedButton(
            onPressed: () async {
              await OpenFilex.open(filePath);
              Navigator.pop(dialogContext);
            },
            child: const Text('Open File'),
          ),
        ],
      ),
    );
  }

  static void _showShareDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('📤 Receipt Ready'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.share, size: 48, color: Colors.blue),
            SizedBox(height: 16),
            Text('Your receipt is ready to be shared.'),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('OK'))],
      ),
    );
  }

  static void _showErrorDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('❌ Error'),
        content: const Text('Could not save receipt. Please try again.'),
        actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('OK'))],
      ),
    );
  }
}