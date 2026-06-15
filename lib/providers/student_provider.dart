import 'dart:typed_data'; // ADD THIS IMPORT
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/student_model.dart';
import '../services/api_service.dart';
import '../utils/pdf_generator.dart';

final studentProvider = StateNotifierProvider<StudentNotifier, StudentState>((ref) {
  final apiService = ref.read(apiServiceProvider);
  return StudentNotifier(apiService);
});

class StudentState {
  final bool isLoading;
  final List<Student> students;
  final Student? selectedStudent;
  final String? error;
  final bool paymentSuccess;

  StudentState({
    this.isLoading = false,
    this.students = const [],
    this.selectedStudent,
    this.error,
    this.paymentSuccess = false,
  });

  StudentState copyWith({
    bool? isLoading,
    List<Student>? students,
    Student? selectedStudent,
    String? error,
    bool? paymentSuccess,
  }) {
    return StudentState(
      isLoading: isLoading ?? this.isLoading,
      students: students ?? this.students,
      selectedStudent: selectedStudent ?? this.selectedStudent,
      error: error ?? this.error,
      paymentSuccess: paymentSuccess ?? this.paymentSuccess,
    );
  }
}

class StudentNotifier extends StateNotifier<StudentState> {
  final ApiService _apiService;

  StudentNotifier(this._apiService) : super(StudentState());

  Future<void> fetchStudents() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final response = await _apiService.get('/fees/students');
      final studentsResponse = StudentsResponse.fromJson(response.data);
      
      state = state.copyWith(
        isLoading: false,
        students: studentsResponse.data,
        error: null,
      );
      
      if (studentsResponse.data.isNotEmpty) {
        state = state.copyWith(selectedStudent: studentsResponse.data.first);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> payFee(String studentId, double amount, String paymentMode, BuildContext context) async {
    state = state.copyWith(isLoading: true, error: null, paymentSuccess: false);
    try {
      final request = PaymentRequest(
        studentId: studentId,
        amount: amount,
        paymentMode: paymentMode,
      );
      
      final response = await _apiService.post(
        '/fees/pay',
        data: request.toJson(),
        isBinary: true,
      );

      if (response.statusCode == 200) {
        final contentType = response.headers['content-type']?.toString() ?? '';
        
        if (contentType.contains('application/pdf')) {
          final pdfBytes = response.data as Uint8List;
          final fileName = 'fee_receipt_${DateTime.now().millisecondsSinceEpoch}.pdf';
          await PdfGenerator.savePdf(pdfBytes, fileName, context);
        } else {
          String message = 'Payment processed successfully';
          
          if (response.data is Map) {
            message = response.data['message'] ?? response.data['error'] ?? message;
          } else if (response.data is String) {
            message = response.data;
          }
          
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
        
        await fetchStudents();
        state = state.copyWith(paymentSuccess: true);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  void selectStudent(Student student) {
    state = state.copyWith(selectedStudent: student);
  }

  void clearPaymentSuccess() {
    state = state.copyWith(paymentSuccess: false);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}