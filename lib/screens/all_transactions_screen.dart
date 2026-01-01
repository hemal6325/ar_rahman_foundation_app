import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AllTransactionsScreen extends StatefulWidget {
  const AllTransactionsScreen({super.key});

  @override
  State<AllTransactionsScreen> createState() => _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends State<AllTransactionsScreen> {
  @override
  void initState() {
    super.initState();
    // Ensure data is loaded
    Future.microtask(
      () => Provider.of<TransactionProvider>(
        context,
        listen: false,
      ).fetchDashboardData(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transProvider = Provider.of<TransactionProvider>(context);

    // *** PREMIUM COLOR PALETTE ***
    final Color darkGreen = const Color(0xFF0F3D3E);
    final Color softGreen = const Color(0xFFE2F1F1);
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
        title: Column(
          children: [
            Text(
              "Transaction History",
              style: TextStyle(
                color: darkGreen,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            Text(
              "Daily Ledger",
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              // Filter logic can be added here later
            },
            icon: Icon(Icons.filter_list_rounded, color: darkGreen),
          ),
        ],
      ),

      body: transProvider.isLoading
          ? Center(child: CircularProgressIndicator(color: darkGreen))
          : transProvider.transactions.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_rounded,
                    size: 80,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "No transactions found",
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: transProvider.transactions.length,
              itemBuilder: (context, index) {
                final data = transProvider.transactions[index];

                // Logic to determine type (Income vs Expense)
                bool isIncome = [
                  'deposit',
                  'joining_fee',
                  'loan_return',
                  'profit_return',
                  'capital_return',
                  'loan_settlement_income',
                ].contains(data.type);

                // Colors & Icons based on type
                Color itemColor = isIncome ? darkGreen : redAccent;
                Color itemBgColor = isIncome ? softGreen : Colors.red.shade50;
                IconData itemIcon;

                if (data.type == 'deposit')
                  itemIcon = Icons.savings_rounded;
                else if (data.type == 'loan_given')
                  itemIcon = Icons.credit_score_rounded;
                else if (data.type == 'loan_return')
                  itemIcon = Icons.keyboard_return_rounded;
                else if (data.type == 'expense_op' ||
                    data.type == 'expense_project')
                  itemIcon = Icons.receipt_long_rounded;
                else if (data.type == 'profit_return')
                  itemIcon = Icons.trending_up_rounded;
                else
                  itemIcon = isIncome
                      ? Icons.arrow_downward_rounded
                      : Icons.arrow_upward_rounded;

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Icon Box
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: itemBgColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(itemIcon, color: itemColor, size: 22),
                      ),
                      const SizedBox(width: 15),

                      // Description & Date
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.description,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time_rounded,
                                  size: 12,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  DateFormat(
                                    'dd MMM yyyy, hh:mm a',
                                  ).format(data.date),
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            // Show Member Name if available and different from description
                            if (data.memberName.isNotEmpty &&
                                !data.description.contains(data.memberName))
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  data.memberName,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: darkGreen.withOpacity(0.7),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Amount
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "${isIncome ? '+' : '-'} ৳${data.amount.toStringAsFixed(0)}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: itemColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: itemColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              isIncome ? "Credit" : "Debit",
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: itemColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
