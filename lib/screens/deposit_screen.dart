import 'package:intl/intl.dart';
import '../models/member_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/member_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/loan_provider.dart'; // Added for checking loan status

class DepositScreen extends StatefulWidget {
  const DepositScreen({super.key});

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  // Controllers
  final _amountController = TextEditingController();
  final _fineController = TextEditingController();
  final _searchController = TextEditingController(); // For Searching Member

  // State Variables
  MemberModel? _selectedMember;
  String _selectedMonth = DateFormat('MMMM').format(DateTime.now());
  String _selectedYear = DateFormat('yyyy').format(DateTime.now());
  DateTime _selectedDate = DateTime.now();
  String _transactionType = 'deposit'; // 'deposit' or 'loan_return'

  bool _isLoading = false;
  bool _isAlreadyPaid = false; // To show warning if month is paid
  double _activeLoanDue = 0; // To show if member has loan

  // Colors
  final Color darkGreen = const Color(0xFF0F3D3E);
  final Color softGreen = const Color(0xFFE2F1F1);
  final Color goldColor = const Color(0xFFD4AF37);
  final Color bgColor = const Color(0xFFF8F9FD);
  final Color redAccent = const Color(0xFFFF6B6B);

  // Lists
  final List<String> months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  final List<String> years = List.generate(
    10,
    (index) => (2024 + index).toString(),
  );

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<MemberProvider>(context, listen: false).fetchMembers();
      Provider.of<LoanProvider>(context, listen: false).fetchLoans();
    });
  }

  // 1. Logic: Check if already paid when Member or Month changes
  void _checkStatus() async {
    if (_selectedMember == null) return;

    // Check Duplicate Savings
    bool paid = await Provider.of<TransactionProvider>(
      context,
      listen: false,
    ).checkDuplicateSavings(_selectedMember!.id, _selectedMonth, _selectedYear);

    // Check Loan Status
    double loanDue = 0;
    try {
      final loans = Provider.of<LoanProvider>(context, listen: false).loans;
      final activeLoan = loans.firstWhere(
        (l) =>
            l.memberId == _selectedMember!.id && l.isApproved && !l.isFullyPaid,
      );
      loanDue = activeLoan.principalAmount - activeLoan.paidAmount;
    } catch (e) {
      loanDue = 0;
    }

    setState(() {
      _isAlreadyPaid = paid;
      _activeLoanDue = loanDue;
    });
  }

  // 2. Logic: Date Picker
  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2022),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.light(
            primary: darkGreen,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() => _selectedDate = pickedDate);
    });
  }

  // 3. Logic: Submit Data
  Future<void> _submitData() async {
    final amount = double.tryParse(_amountController.text);
    final fine = double.tryParse(_fineController.text) ?? 0;

    if (_selectedMember == null || amount == null || amount <= 0) {
      _showError('Please select a member and enter valid amount.');
      return;
    }

    if (_transactionType == 'deposit' && _isAlreadyPaid) {
      _showError('Warning: This month is already paid!');
      // We allow it but show warning. Add 'return' if you want to block it.
    }

    setState(() => _isLoading = true);

    try {
      await Provider.of<TransactionProvider>(context, listen: false).addDeposit(
        memberId: _selectedMember!.id,
        memberName: _selectedMember!.name,
        amount: amount,
        fine: fine,
        month: _selectedMonth,
        year: _selectedYear,
        type: _transactionType, // Logic: Can be 'deposit' or 'loan_return'
        date: _selectedDate,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Transaction Successful!'),
            backgroundColor: darkGreen,
          ),
        );
      }
    } catch (e) {
      _showError(e.toString());
    }
    setState(() => _isLoading = false);
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  // 4. Logic: Member Search Modal
  void _showMemberSearch() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                "Select Member",
                style: TextStyle(
                  color: darkGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: "Search name...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onChanged: (val) => setState(() {}), // Refresh list
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Consumer<MemberProvider>(
                  builder: (ctx, provider, _) {
                    final filtered = provider.members
                        .where(
                          (m) => m.name.toLowerCase().contains(
                            _searchController.text.toLowerCase(),
                          ),
                        )
                        .toList();

                    return ListView.builder(
                      controller: controller,
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) {
                        final m = filtered[i];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: softGreen,
                            child: Text(
                              m.name[0],
                              style: TextStyle(color: darkGreen),
                            ),
                          ),
                          title: Text(
                            m.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(m.phone),
                          onTap: () {
                            setState(() {
                              _selectedMember = m;
                              _checkStatus(); // Load logic
                            });
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: darkGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "New Transaction",
          style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =============================
            // 1. TRANSACTION TYPE TOGGLE
            // =============================
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  _buildToggleBtn("Savings", 'deposit'),
                  _buildToggleBtn("Loan Return", 'loan_return'),
                ],
              ),
            ),
            const SizedBox(height: 25),

            // =============================
            // 2. MEMBER SELECTOR & PREVIEW
            // =============================
            const Text(
              "Member",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),

            GestureDetector(
              onTap: _showMemberSearch,
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: darkGreen.withOpacity(0.1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: _selectedMember == null
                          ? Colors.grey[200]
                          : goldColor,
                      child: Icon(
                        Icons.person,
                        color: _selectedMember == null
                            ? Colors.grey
                            : Colors.white,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _selectedMember?.name ?? "Select a Member",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: _selectedMember == null
                                  ? Colors.grey
                                  : Colors.black87,
                            ),
                          ),
                          if (_selectedMember != null)
                            Text(
                              _selectedMember!.phone,
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_drop_down_circle, color: darkGreen),
                  ],
                ),
              ),
            ),

            // *** LOGIC: LIVE STATS PREVIEW ***
            if (_selectedMember != null) ...[
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: softGreen,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "Current Savings",
                            style: TextStyle(color: darkGreen, fontSize: 10),
                          ),
                          Text(
                            "৳${_selectedMember!.totalDeposit.toStringAsFixed(0)}",
                            style: TextStyle(
                              color: darkGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "Loan Due",
                            style: TextStyle(color: Colors.red, fontSize: 10),
                          ),
                          Text(
                            "৳${_activeLoanDue.toStringAsFixed(0)}",
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 25),

            // =============================
            // 3. MONTH & YEAR
            // =============================
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Month",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedMonth,
                            isExpanded: true,
                            items: months
                                .map(
                                  (m) => DropdownMenuItem(
                                    value: m,
                                    child: Text(m),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              setState(() => _selectedMonth = val!);
                              _checkStatus(); // Re-check status
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Year",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedYear,
                            isExpanded: true,
                            items: years
                                .map(
                                  (y) => DropdownMenuItem(
                                    value: y,
                                    child: Text(y),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              setState(() => _selectedYear = val!);
                              _checkStatus();
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // *** LOGIC: DUPLICATE WARNING ***
            if (_isAlreadyPaid && _transactionType == 'deposit')
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Colors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        "Status: Paid for this month.",
                        style: TextStyle(
                          color: Colors.deepOrange,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(Icons.check_circle, color: Colors.green),
                  ],
                ),
              ),

            const SizedBox(height: 25),

            // =============================
            // 4. AMOUNT & FINE
            // =============================
            const Text(
              "Amount",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: darkGreen,
                ),
                decoration: const InputDecoration(
                  hintText: "0.00",
                  prefixText: "৳ ",
                  border: InputBorder.none,
                ),
              ),
            ),

            // Fine Section (Only for Deposit)
            if (_transactionType == 'deposit') ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange.shade300,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    "Late Fee / Fine",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.orange.shade100),
                ),
                child: TextField(
                  controller: _fineController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: "Enter fine amount if any",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 25),

            // =============================
            // 5. DATE PICKER
            // =============================
            GestureDetector(
              onTap: _presentDatePicker,
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Transaction Date",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        Text(
                          DateFormat('dd MMM yyyy').format(_selectedDate),
                          style: TextStyle(
                            color: darkGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          Icons.calendar_today_rounded,
                          color: darkGreen,
                          size: 20,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // =============================
            // 6. SUBMIT BUTTON
            // =============================
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  foregroundColor: Colors.white,
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  shadowColor: darkGreen.withOpacity(0.4),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _transactionType == 'deposit'
                            ? "CONFIRM DEPOSIT"
                            : "CONFIRM REPAYMENT",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Helper: Toggle Button
  Widget _buildToggleBtn(String label, String value) {
    bool isSelected = _transactionType == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _transactionType = value;
          _checkStatus();
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? darkGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
