import 'package:intl/intl.dart';
import '../models/member_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/loan_provider.dart';
import '../providers/member_provider.dart';
import '../models/loan_model.dart'; // Ensure LoanModel is imported

class LoanScreen extends StatefulWidget {
  const LoanScreen({super.key});

  @override
  State<LoanScreen> createState() => _LoanScreenState();
}

class _LoanScreenState extends State<LoanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Controllers for Request
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  final _durationController = TextEditingController(); // e.g., 6 Months
  final _searchController = TextEditingController();

  MemberModel? _selectedMember;
  bool _isLoading = false;

  // Premium Colors
  final Color darkGreen = const Color(0xFF0F3D3E);
  final Color softGreen = const Color(0xFFE2F1F1);
  final Color goldColor = const Color(0xFFD4AF37);
  final Color bgColor = const Color(0xFFF8F9FD);
  final Color redAccent = const Color(0xFFFF6B6B);
  final Color orangeAccent = const Color(0xFFFFA500);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(() {
      Provider.of<MemberProvider>(context, listen: false).fetchMembers();
      Provider.of<LoanProvider>(context, listen: false).fetchLoans();
    });
  }

  // Logic: Member Search Modal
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
                onChanged: (val) => setState(() {}),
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
                            setState(() => _selectedMember = m);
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

  // Logic: Submit Loan Request
  void _submitLoanRequest() async {
    final amount = double.tryParse(_amountController.text);
    if (_selectedMember == null || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid Input"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await Provider.of<LoanProvider>(context, listen: false).addLoanRequest(
        memberId: _selectedMember!.id,
        memberName: _selectedMember!.name,
        amount: amount,
        duration: _durationController.text.isEmpty
            ? "Flexible"
            : _durationController.text,
        reason: _reasonController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Loan Requested Successfully!"),
            backgroundColor: darkGreen,
          ),
        );
        _amountController.clear();
        _reasonController.clear();
        _durationController.clear();
        setState(() => _selectedMember = null);
        _tabController.animateTo(1); // Switch to list tab
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: darkGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Loan Management",
          style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: darkGreen,
          unselectedLabelColor: Colors.grey,
          indicatorColor: goldColor,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: "New Request"),
            Tab(text: "All Loans"),
          ],
        ),
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          // TAB 1: NEW LOAN FORM
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Member Selector
                const Text(
                  "Select Borrower",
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
                          child: Text(
                            _selectedMember?.name ?? "Select Member",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: _selectedMember == null
                                  ? Colors.grey
                                  : Colors.black87,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_drop_down_circle, color: darkGreen),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // Amount
                const Text(
                  "Loan Amount",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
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

                const SizedBox(height: 25),

                // Duration & Reason
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Duration (Month)",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: TextField(
                              controller: _durationController,
                              decoration: const InputDecoration(
                                hintText: "e.g. 6",
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 25),
                const Text(
                  "Reason (Optional)",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: TextField(
                    controller: _reasonController,
                    decoration: const InputDecoration(
                      hintText: "Business, Medical etc.",
                      border: InputBorder.none,
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitLoanRequest,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: darkGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "SUBMIT REQUEST",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),

          // TAB 2: ALL LOANS LIST
          Consumer<LoanProvider>(
            builder: (context, loanProvider, child) {
              if (loanProvider.loans.isEmpty) {
                return Center(
                  child: Text(
                    "No active loans found",
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: loanProvider.loans.length,
                itemBuilder: (context, index) {
                  final loan = loanProvider.loans[index];

                  // Status Logic
                  Color statusColor;
                  String statusText;
                  if (loan.isFullyPaid) {
                    statusColor = Colors.green;
                    statusText = "PAID";
                  } else if (loan.isApproved) {
                    statusColor = orangeAccent;
                    statusText = "ACTIVE";
                  } else if (loan.isRejected) {
                    statusColor = redAccent;
                    statusText = "REJECTED";
                  } else {
                    statusColor = Colors.blue;
                    statusText = "PENDING";
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loan.memberName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  DateFormat(
                                    'dd MMM yyyy',
                                  ).format(loan.requestDate),
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                statusText,
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 25),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildStatItem(
                              "Principal",
                              "৳${loan.principalAmount.toStringAsFixed(0)}",
                              darkGreen,
                            ),
                            _buildStatItem(
                              "Paid",
                              "৳${loan.paidAmount.toStringAsFixed(0)}",
                              Colors.green,
                            ),
                            _buildStatItem(
                              "Due",
                              "৳${(loan.principalAmount - loan.paidAmount).toStringAsFixed(0)}",
                              redAccent,
                            ),
                          ],
                        ),

                        // Action Buttons for Pending Loans (Admin Logic)
                        if (!loan.isApproved &&
                            !loan.isRejected &&
                            !loan.isFullyPaid) ...[
                          const SizedBox(height: 15),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    loanProvider.rejectLoan(
                                      loan.id,
                                    ); // Assuming this method exists
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: redAccent,
                                    side: BorderSide(color: redAccent),
                                  ),
                                  child: const Text("Reject"),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    loanProvider.approveLoan(
                                      loan.id,
                                    ); // Assuming this method exists
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: darkGreen,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text("Approve"),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
