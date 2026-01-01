import 'package:intl/intl.dart';
import '../models/member_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/loan_provider.dart';
import '../providers/member_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MemberDetailsScreen extends StatefulWidget {
  final MemberModel member;

  const MemberDetailsScreen({super.key, required this.member});

  @override
  State<MemberDetailsScreen> createState() => _MemberDetailsScreenState();
}

class _MemberDetailsScreenState extends State<MemberDetailsScreen> {
  @override
  void initState() {
    super.initState();
    // Load loan data to check active loans
    Future.microtask(
      () => Provider.of<LoanProvider>(context, listen: false).fetchLoans(),
    );
  }

  @override
  Widget build(BuildContext context) {
    // *** PREMIUM COLOR PALETTE ***
    final Color darkGreen = const Color(0xFF0F3D3E);
    final Color softGreen = const Color(0xFFE2F1F1);
    final Color goldColor = const Color(0xFFD4AF37);
    final Color bgColor = const Color(0xFFF8F9FD);
    final Color redAccent = const Color(0xFFFF6B6B);

    return Scaffold(
      backgroundColor: bgColor,

      // 1. APP BAR
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: darkGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Member Profile",
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              // Edit Feature (Optional)
            },
            icon: Icon(Icons.edit_note_rounded, color: darkGreen),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ===========================
            // 2. PROFILE HERO CARD
            // ===========================
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: darkGreen.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: goldColor, width: 2),
                    ),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: softGreen,
                      child: Text(
                        widget.member.name.isNotEmpty
                            ? widget.member.name[0].toUpperCase()
                            : '?',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: darkGreen,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Name & ID
                  Text(
                    widget.member.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Member Since: ${DateFormat('MMM yyyy').format(widget.member.joiningDate)}",
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),

                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 10),

                  // Contact Details Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildContactItem(
                        Icons.phone_iphone_rounded,
                        widget.member.phone,
                        "Phone",
                      ),
                      _buildContactItem(
                        Icons.location_on_rounded,
                        widget.member.address,
                        "Address",
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // ===========================
            // 3. STATS GRID (Bento Style)
            // ===========================
            Consumer<LoanProvider>(
              builder: (context, loanProvider, child) {
                double loanDue = 0;
                bool hasLoan = false;
                try {
                  final activeLoan = loanProvider.loans.firstWhere(
                    (l) =>
                        l.memberId == widget.member.id &&
                        l.isApproved &&
                        !l.isFullyPaid,
                  );
                  loanDue = activeLoan.principalAmount - activeLoan.paidAmount;
                  hasLoan = true;
                } catch (e) {
                  hasLoan = false;
                }

                return Row(
                  children: [
                    // Savings Box
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: darkGreen,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: darkGreen.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.savings_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            const SizedBox(height: 15),
                            const Text(
                              "Total Savings",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "৳${widget.member.totalDeposit.toStringAsFixed(0)}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),

                    // Loan Box
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: hasLoan
                                ? redAccent.withOpacity(0.5)
                                : Colors.transparent,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.05),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: hasLoan
                                    ? redAccent.withOpacity(0.1)
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.credit_score_rounded,
                                color: hasLoan ? redAccent : Colors.grey,
                                size: 20,
                              ),
                            ),
                            const SizedBox(height: 15),
                            Text(
                              hasLoan ? "Active Loan Due" : "No Active Loan",
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              hasLoan
                                  ? "৳${loanDue.toStringAsFixed(0)}"
                                  : "---",
                              style: TextStyle(
                                color: hasLoan ? redAccent : Colors.grey[400],
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 30),

            // ===========================
            // 4. TRANSACTION HISTORY
            // ===========================
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Recent Activity",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            const SizedBox(height: 15),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('transactions')
                  .where('memberId', isEqualTo: widget.member.id)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting)
                  return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Text(
                        "No transactions yet.",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  );
                }

                // Sort client-side
                var transactions = snapshot.data!.docs;
                transactions.sort((a, b) {
                  Timestamp dateA = a['date'] ?? Timestamp.now();
                  Timestamp dateB = b['date'] ?? Timestamp.now();
                  return dateB.compareTo(dateA);
                });

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    var data =
                        transactions[index].data() as Map<String, dynamic>;

                    String type = data['type'] ?? '';
                    double amount = (data['amount'] ?? 0).toDouble();
                    DateTime date = (data['date'] as Timestamp).toDate();

                    // Icon & Color Logic
                    bool isIncome = [
                      'deposit',
                      'joining_fee',
                      'loan_return',
                      'profit_return',
                      'capital_return',
                    ].contains(type);
                    Color itemColor = isIncome ? darkGreen : redAccent;
                    IconData itemIcon = isIncome
                        ? Icons.arrow_downward_rounded
                        : Icons.arrow_upward_rounded;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: itemColor.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(itemIcon, color: itemColor, size: 20),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['description'] ?? 'Transaction',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('dd MMM, hh:mm a').format(date),
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "${isIncome ? '+' : '-'} ৳${amount.toStringAsFixed(0)}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: itemColor,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 40),

            // ===========================
            // 5. DANGER ZONE (Close Account)
            // ===========================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _confirmCloseAccount(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: redAccent.withOpacity(0.1),
                  foregroundColor: redAccent,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person_off_rounded),
                    SizedBox(width: 10),
                    Text(
                      "CLOSE ACCOUNT / RESIGN",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Helper for Contact Info
  Widget _buildContactItem(IconData icon, String text, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey[400], size: 24),
        const SizedBox(height: 5),
        Text(
          text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 10)),
      ],
    );
  }

  // Smart Settlement Logic (Unchanged from before)
  void _confirmCloseAccount(BuildContext context) {
    final loanProvider = Provider.of<LoanProvider>(context, listen: false);

    double loanDue = 0;
    try {
      final activeLoan = loanProvider.loans.firstWhere(
        (l) => l.memberId == widget.member.id && l.isApproved && !l.isFullyPaid,
      );
      loanDue = activeLoan.principalAmount - activeLoan.paidAmount;
    } catch (e) {
      loanDue = 0;
    }

    double totalSavings = widget.member.totalDeposit;
    double netBalance = totalSavings - loanDue;

    bool isDue = netBalance < 0;
    double finalShowAmount = netBalance.abs();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isDue ? "Collect Due & Close?" : "Refund & Close?",
          style: TextStyle(
            color: isDue ? Colors.red : Colors.green,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Settlement Summary:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [const Text("Total Savings:"), Text("৳ $totalSavings")],
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Less Loan Due:"),
                Text("- ৳ $loanDue", style: const TextStyle(color: Colors.red)),
              ],
            ),
            const Divider(thickness: 1.5),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDue ? Colors.red.shade50 : Colors.green.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    isDue ? Icons.arrow_circle_down : Icons.arrow_circle_up,
                    color: isDue ? Colors.red : Colors.green,
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDue ? "COLLECT:" : "REFUND:",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isDue ? Colors.red : Colors.green,
                        ),
                      ),
                      Text(
                        "৳ ${finalShowAmount.toStringAsFixed(0)}",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDue ? Colors.red : Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await Provider.of<MemberProvider>(
                context,
                listen: false,
              ).closeMemberAccount(
                memberId: widget.member.id,
                memberName: widget.member.name,
                netBalance: netBalance,
              );
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isDue
                          ? "Due Collected & Account Closed!"
                          : "Refunded & Account Closed!",
                    ),
                    backgroundColor: isDue ? Colors.orange : Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDue ? Colors.red : Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(isDue ? "Confirm Collection" : "Confirm Refund"),
          ),
        ],
      ),
    );
  }
}
