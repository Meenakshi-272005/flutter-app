// lib/models/student_model.dart
class Student {
  final String studentId;
  final String name;
  final String className;
  final double totalFees;
  final double paidFees;
  final double pendingFees;
  final List<Payment> feeHistory;

  Student({
    required this.studentId,
    required this.name,
    required this.className,
    required this.totalFees,
    required this.paidFees,
    required this.pendingFees,
    this.feeHistory = const [],
  });

  factory Student.fromJson(Map<String, dynamic> json) {
    var history = <Payment>[];
    if (json['feeHistory'] != null) {
      history = List<Payment>.from(
        json['feeHistory'].map((x) => Payment.fromJson(x)),
      );
    }

    return Student(
      studentId: json['studentId'] ?? '',
      name: json['name'] ?? '',
      className: json['className'] ?? '',
      totalFees: (json['totalFees'] ?? 0).toDouble(),
      paidFees: (json['paidFees'] ?? 0).toDouble(),
      pendingFees: (json['pendingFees'] ?? 0).toDouble(),
      feeHistory: history,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'name': name,
      'className': className,
      'totalFees': totalFees,
      'paidFees': paidFees,
      'pendingFees': pendingFees,
      'feeHistory': feeHistory.map((e) => e.toJson()).toList(),
    };
  }
}

class Payment {
  final double amount;
  final String paymentDate;
  final String receiptNo;
  final String paymentMode;

  Payment({
    required this.amount,
    required this.paymentDate,
    required this.receiptNo,
    required this.paymentMode,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      amount: (json['amount'] ?? 0).toDouble(),
      paymentDate: json['paymentDate'] ?? '',
      receiptNo: json['receiptNo'] ?? '',
      paymentMode: json['paymentMode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'paymentDate': paymentDate,
      'receiptNo': receiptNo,
      'paymentMode': paymentMode,
    };
  }
}

class PaymentRequest {
  final String studentId;
  final double amount;
  final String paymentMode;

  PaymentRequest({
    required this.studentId,
    required this.amount,
    required this.paymentMode,
  });

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'amount': amount,
        'paymentMode': paymentMode,
      };
}

class StudentsResponse {
  final bool success;
  final List<Student> data;

  StudentsResponse({required this.success, required this.data});

  factory StudentsResponse.fromJson(Map<String, dynamic> json) {
    var list = <Student>[];
    if (json['data'] != null) {
      list = List<Student>.from(json['data'].map((x) => Student.fromJson(x)));
    }
    return StudentsResponse(
      success: json['success'] ?? false,
      data: list,
    );
  }
}