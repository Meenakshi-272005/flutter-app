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