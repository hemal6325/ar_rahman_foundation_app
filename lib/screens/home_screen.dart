import 'loan_screen.dart';
import 'deposit_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'documents_screen.dart';
import 'package:intl/intl.dart';
import 'member_list_screen.dart';
import 'add_expense_screen.dart';
import 'receipt_list_screen.dart';
import 'all_transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/member_provider.dart';
import '../providers/transaction_provider.dart';
import 'package:ar_rahman_foundation/screens/add_member_screen.dart';

// Class Name changed to HomeScreen to match your main.dart
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<TransactionProvider>(
        context,
        listen: false,
      ).fetchDashboardData();
      Provider.of<MemberProvider>(context, listen: false).fetchMembers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final transProvider = Provider.of<TransactionProvider>(context);

    // *** PREMIUM COLORS ***
    final Color darkGreen = const Color(0xFF0F3D3E);
    final Color softGreen = const Color(0xFFE2F1F1);
    final Color goldColor = const Color(0xFFD4AF37);
    final Color bgColor = const Color(0xFFF8F9FD);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: goldColor, width: 2),
              ),
              child: CircleAvatar(
                backgroundColor: darkGreen,
                child: const Icon(Icons.person, color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Welcome Back,",
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const Text(
                  "Admin Panel",
                  style: TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: Icon(
              Icons.notifications_none_rounded,
              color: Colors.grey[800],
              size: 28,
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            // 1. BENTO GRID (Balance Section)
            SizedBox(
              height: 180,
              child: Row(
                children: [
                  // Main Balance Card
                  Expanded(
                    flex: 6,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [darkGreen, const Color(0xFF1E5F61)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: darkGreen.withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white10,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet,
                                  color: Colors.white70,
                                  size: 20,
                                ),
                              ),
                              const Icon(
                                Icons.more_horiz,
                                color: Colors.white38,
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Total Balance",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                "৳ ${transProvider.totalBalance.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),

                  // Income & Expense Small Cards
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        Expanded(
                          child: _statCard(
                            "Income",
                            transProvider.totalIncome,
                            Icons.arrow_downward_rounded,
                            Colors.white,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(height: 15),
                        Expanded(
                          child: _statCard(
                            "Expense",
                            transProvider.totalExpense,
                            Icons.arrow_upward_rounded,
                            Colors.white,
                            Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 2. QUICK ACTIONS (Grid Layout)
            const Align(
              alignment: Alignment.centerLeft, // বাম দিকে অ্যালাইন করা হলো
              child: Text(
                "Quick Actions",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            const SizedBox(height: 15),

            Column(
              children: [
                // 1st ROW: 4 Items
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _actionBtn(
                        "Add Member",
                        Icons.person_add_alt_1_rounded,
                        Colors.teal,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddMemberScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: _actionBtn(
                        "Deposit",
                        Icons.savings_rounded,
                        Colors.purple,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DepositScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: _actionBtn(
                        "Loan",
                        Icons.credit_score_rounded,
                        Colors.orange,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoanScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    Expanded(
                      child: _actionBtn(
                        "Expense",
                        Icons.receipt_long_rounded,
                        Colors.red,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddExpenseScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20), // Vertical Gap
                // 2nd ROW: 2 Items + 2 Empty Spacers (To align perfectly)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _actionBtn(
                        "All Members",
                        Icons.groups_rounded,
                        Colors.blue,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MemberListScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    // 🔥 NEW: Documents Button Added Here
                    Expanded(
                      child: _actionBtn(
                        "Documents",
                        Icons.picture_as_pdf_rounded,
                        Colors.indigo,
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DocumentsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    // বাকি ২টি ঘর ফাঁকা রাখা হলো যাতে সাইজ ঠিক থাকে
                    const Expanded(child: SizedBox()),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 30),

            // 3. RECENT TRANSACTIONS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Recent Transactions",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AllTransactionsScreen(),
                    ),
                  ),
                  child: Text(
                    "View All",
                    style: TextStyle(
                      color: darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transProvider.transactions.length > 5
                  ? 5
                  : transProvider.transactions.length,
              itemBuilder: (context, index) {
                final data = transProvider.transactions[index];
                bool isIncome = [
                  'deposit',
                  'profit_return',
                  'loan_return',
                  'joining_fee',
                  'loan_settlement_income',
                ].contains(data.type);

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isIncome ? softGreen : Colors.red.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isIncome
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_upward_rounded,
                          color: isIncome ? darkGreen : Colors.red,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.description,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('dd MMM, hh:mm a').format(data.date),
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        "${isIncome ? '+' : '-'} ৳${data.amount.toStringAsFixed(0)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isIncome ? darkGreen : Colors.red,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),

      // 4. FLOATING ISLAND NAVIGATION
      extendBody: true,
      bottomNavigationBar: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        height: 70,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(35),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              onPressed: () {},
              icon: Icon(Icons.grid_view_rounded, color: darkGreen, size: 28),
            ),
            IconButton(
              onPressed: () {
                // এই লাইনটি বসান:
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportsScreen()),
                );
              },
              icon: const Icon(
                Icons.pie_chart_outline_rounded,
                color: Colors.grey,
                size: 28,
              ),
            ),

            // Floating Add Button
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DepositScreen()),
              ),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: goldColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: goldColor.withOpacity(0.4),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 30),
              ),
            ),

            IconButton(
              onPressed: () {
                // 🔥 এখানে চেঞ্জ করুন:
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReceiptListScreen()),
                );
              },
              icon: const Icon(
                Icons.receipt_long_rounded,
                color: Colors.grey,
                size: 28,
              ),
            ),

            IconButton(
              onPressed: () {
                // এই লাইনটি যোগ করুন:
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
              icon: const Icon(
                Icons.settings_outlined,
                color: Colors.grey,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(
    String title,
    double amount,
    IconData icon,
    Color iconColor,
    Color iconBg,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.grey[500], fontSize: 11),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 10),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            amount > 999
                ? "৳${(amount / 1000).toStringAsFixed(1)}k"
                : "৳${amount.toStringAsFixed(0)}",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 55,
            width: 55,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1), // হালকা ব্যাকগ্রাউন্ড
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey[700],
              fontSize:
                  11, // ফন্ট সাইজ একটু ছোট করা হলো যাতে ২ লাইনে ভেঙে না যায়
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
