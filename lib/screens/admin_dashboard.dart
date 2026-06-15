import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/student_provider.dart';
import '../models/student_model.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class AdminDashboard extends ConsumerStatefulWidget {
  const AdminDashboard({super.key});

  @override
  ConsumerState<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends ConsumerState<AdminDashboard> {
  int _selectedIndex = 0;
  final _nameController = TextEditingController();
  final _classController = TextEditingController();
  final _feesController = TextEditingController();
  List<Map<String, dynamic>> _unlinkedUsers = [];
  bool _isLoadingUsers = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(studentProvider.notifier).fetchStudents();
      _fetchUnlinkedUsers();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _classController.dispose();
    _feesController.dispose();
    super.dispose();
  }

  Future<void> _fetchUnlinkedUsers() async {
    setState(() {
      _isLoadingUsers = true;
    });
    
    try {
      final apiService = ref.read(apiServiceProvider);
      final response = await apiService.get('/users/unlinked');
      if (response.statusCode == 200) {
        setState(() {
          _unlinkedUsers = List<Map<String, dynamic>>.from(response.data['data']);
        });
        debugPrint('✅ Found ${_unlinkedUsers.length} unlinked users');
      }
    } catch (e) {
      debugPrint('❌ Error fetching unlinked users: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading unlinked users: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isLoadingUsers = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final studentState = ref.watch(studentProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          if (authState.user != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Center(
                child: Text(
                  'Welcome, ${authState.user!.name}',
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(studentProvider.notifier).fetchStudents();
              _fetchUnlinkedUsers();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authStateProvider.notifier).logout();
              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            labelType: NavigationRailLabelType.selected,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.people),
                selectedIcon: Icon(Icons.people),
                label: Text('Students'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.person_add),
                selectedIcon: Icon(Icons.person_add),
                label: Text('Add Student'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.link),
                selectedIcon: Icon(Icons.link),
                label: Text('Link Users'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.payment),
                selectedIcon: Icon(Icons.payment),
                label: Text('Payments'),
              ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: _selectedIndex == 0
                  ? _buildStudentList(studentState)
                  : _selectedIndex == 1
                      ? _buildAddStudentForm()
                      : _selectedIndex == 2
                          ? _buildLinkUsersTab()
                          : _buildPaymentsList(studentState),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentList(StudentState studentState) {
    if (studentState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (studentState.students.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No students found', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('Add a student to get started', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Students List (${studentState.students.length})',
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: studentState.students.length,
            itemBuilder: (context, index) {
              final student = studentState.students[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue[100],
                    child: Text(
                      student.name.isNotEmpty ? student.name[0].toUpperCase() : '?',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(student.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ID: ${student.studentId}'),
                      Text('Class: ${student.className}'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (student.pendingFees > 0)
                        IconButton(
                          icon: const Icon(Icons.payment, color: Colors.green),
                          onPressed: () => _showPaymentDialog(student),
                          tooltip: 'Make Payment',
                        ),
                      IconButton(
                        icon: const Icon(Icons.visibility),
                        onPressed: () => _showStudentDetails(student),
                        tooltip: 'View Details',
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAddStudentForm() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add New Student',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Student Name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _classController,
                    decoration: const InputDecoration(
                      labelText: 'Class',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.class_),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _feesController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Total Fees (₹)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _addStudent,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Add Student'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkUsersTab() {
    if (_isLoadingUsers) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Link Students to Users',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_unlinkedUsers.length} unlinked users found',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _fetchUnlinkedUsers,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        
        Expanded(
          child: _unlinkedUsers.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, size: 64, color: Colors.green),
                      SizedBox(height: 16),
                      Text(
                        'All users are linked!',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'No unlinked users found.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _unlinkedUsers.length,
                  itemBuilder: (context, index) {
                    final user = _unlinkedUsers[index];
                    String? selectedStudentId;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.orange[100],
                                  child: Text(
                                    user['name'][0].toUpperCase(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user['name'] ?? 'Unknown',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        user['email'] ?? '',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            
                            StatefulBuilder(
                              builder: (context, setState) {
                                return Column(
                                  children: [
                                    DropdownButtonFormField<String>(
                                      decoration: InputDecoration(
                                        labelText: 'Select Student to Link',
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        prefixIcon: const Icon(Icons.school),
                                      ),
                                      initialValue: selectedStudentId,
                                      hint: const Text('Choose a student'),
                                      items: ref.read(studentProvider).students.map((student) {
                                        return DropdownMenuItem(
                                          value: student.studentId,
                                          child: Text(
                                            '${student.name} (${student.studentId}) - ₹${student.totalFees}',
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          selectedStudentId = value;
                                        });
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: ElevatedButton(
                                        onPressed: selectedStudentId == null
                                            ? null
                                            : () => _linkStudentToUser(
                                                user['email'],
                                                selectedStudentId!,
                                              ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text('Link Student'),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPaymentsList(StudentState studentState) {
    List<Map<String, dynamic>> allPayments = [];
    
    for (var student in studentState.students) {
      for (var payment in student.feeHistory) {
        allPayments.add({
          'student': student,
          'payment': payment,
        });
      }
    }
    
    allPayments.sort((a, b) {
      final paymentA = a['payment'] as Payment;
      final paymentB = b['payment'] as Payment;
      return paymentB.paymentDate.compareTo(paymentA.paymentDate);
    });

    if (allPayments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.payment, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No payments yet', style: TextStyle(fontSize: 18)),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Payments',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: allPayments.length,
            itemBuilder: (context, index) {
              final item = allPayments[index];
              final student = item['student'] as Student;
              final payment = item['payment'] as Payment;
              
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.green[100],
                    child: const Icon(Icons.receipt, color: Colors.green),
                  ),
                  title: Text('₹${payment.amount.toStringAsFixed(2)} - ${student.name}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Receipt: ${payment.receiptNo}'),
                      Text('Mode: ${payment.paymentMode}'),
                    ],
                  ),
                  trailing: Text(
                    payment.paymentDate.split('T')[0],
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _addStudent() async {
    final name = _nameController.text.trim();
    final className = _classController.text.trim();
    final fees = double.tryParse(_feesController.text) ?? 0;

    if (name.isEmpty || className.isEmpty || fees <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields correctly'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      final apiService = ref.read(apiServiceProvider);
      final response = await apiService.post('/fees/students', data: {
        'name': name,
        'className': className,
        'totalFees': fees,
      });

      if (!context.mounted) return;
      Navigator.pop(context);

      if (response.statusCode == 201 || response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Student $name added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        await ref.read(studentProvider.notifier).fetchStudents();
        
        _nameController.clear();
        _classController.clear();
        _feesController.clear();
        
        setState(() {
          _selectedIndex = 0;
        });
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding student: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _linkStudentToUser(String userEmail, String studentId) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      final apiService = ref.read(apiServiceProvider);
      final response = await apiService.post('/users/link-student', data: {
        'studentId': studentId,
        'userEmail': userEmail,
      });

      if (!context.mounted) return;
      Navigator.pop(context);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Student linked successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        await _fetchUnlinkedUsers();
        await ref.read(studentProvider.notifier).fetchStudents();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('The student should now log out and log in again to see their data.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error linking student: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showPaymentDialog(Student student) {
    final amountController = TextEditingController();
    String selectedMode = 'Cash';
    final modes = ['Cash', 'Card', 'UPI', 'Online Transfer'];

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text('Make Payment for ${student.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Pending Fees: ₹${student.pendingFees.toStringAsFixed(2)}', 
                   style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount (₹)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedMode,
                items: modes.map((mode) {
                  return DropdownMenuItem(
                    value: mode,
                    child: Text(mode),
                  );
                }).toList(),
                onChanged: (String? value) {
                  if (value != null) {
                    selectedMode = value;
                  }
                },
                decoration: const InputDecoration(
                  labelText: 'Payment Mode',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text);
                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Enter valid amount'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                if (amount > student.pendingFees) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Amount exceeds pending fees'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext);
                
                ref.read(studentProvider.notifier).payFee(
                  student.studentId,
                  amount,
                  selectedMode,
                  context,
                ).then((_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Payment successful!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                });
              },
              child: const Text('Pay'),
            ),
          ],
        );
      },
    );
  }

  void _showStudentDetails(Student student) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(student.name),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Student ID: ${student.studentId}'),
                Text('Class: ${student.className}'),
                Text('Total Fees: ₹${student.totalFees.toStringAsFixed(2)}'),
                Text('Paid Fees: ₹${student.paidFees.toStringAsFixed(2)}'),
                Text('Pending Fees: ₹${student.pendingFees.toStringAsFixed(2)}'),
                if (student.feeHistory.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Payment History:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 200,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: student.feeHistory.length,
                      itemBuilder: (context, index) {
                        final payment = student.feeHistory[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(payment.receiptNo, 
                                         style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text(payment.paymentDate.split('T')[0]),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('₹${payment.amount.toStringAsFixed(2)}'),
                                  Text(payment.paymentMode),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}