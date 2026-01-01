import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/loan_provider.dart';
import '../providers/member_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction_model.dart'; // Ensure Import

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // Filters
  String _selectedFilter = "All Time"; // Default
  DateTimeRange? _selectedDateRange;

  // Colors
  final Color darkGreen = const Color(0xFF0F3D3E);
  final Color goldColor = const Color(0xFFD4AF37);
  final Color bgColor = const Color(0xFFF8F9FD);
  final Color expenseColor = const Color(0xFFFF6B6B);
  final Color incomeColor = const Color(0xFF4CAF50);

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<TransactionProvider>(
        context,
        listen: false,
      ).fetchDashboardData();
      Provider.of<MemberProvider>(context, listen: false).fetchMembers();
      Provider.of<LoanProvider>(context, listen: false).fetchLoans();
    });
  }

  // --- LOGIC: FILTER DATA ---
  List<TransactionModel> _getFilteredTransactions(
    List<TransactionModel> allData,
  ) {
    if (_selectedFilter == "All Time") return allData;

    DateTime now = DateTime.now();
    DateTime start;
    DateTime end = now;

    if (_selectedFilter == "This Month") {
      start = DateTime(now.year, now.month, 1);
    } else if (_selectedFilter == "Last Month") {
      start = DateTime(now.year, now.month - 1, 1);
      end = DateTime(now.year, now.month, 0); // Last day of prev month
    } else if (_selectedFilter == "Custom" && _selectedDateRange != null) {
      start = _selectedDateRange!.start;
      end = _selectedDateRange!.end;
    } else {
      return allData;
    }

    return allData.where((t) {
      return t.date.isAfter(start.subtract(const Duration(seconds: 1))) &&
          t.date.isBefore(end.add(const Duration(days: 1)));
    }).toList();
  }

  // --- LOGIC: DATE PICKER ---
  void _pickDateRange() async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: darkGreen,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
        _selectedFilter = "Custom";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Providers
    final transProvider = Provider.of<TransactionProvider>(context);
    final memberProvider = Provider.of<MemberProvider>(context);
    final loanProvider = Provider.of<LoanProvider>(context);

    // 1. FILTER THE DATA
    List<TransactionModel> filteredList = _getFilteredTransactions(
      transProvider.transactions,
    );

    // 2. RE-CALCULATE VALUES BASED ON FILTER
    double income = 0;
    double expense = 0;

    for (var trans in filteredList) {
      // Income Logic
      if ([
        'deposit',
        'joining_fee',
        'loan_return',
        'profit_return',
        'loan_settlement_income',
      ].contains(trans.type)) {
        income += trans.amount;
      }
      // Expense Logic
      if ([
        'expense_op',
        'expense_project',
        'member_withdrawal',
        'loan_given',
      ].contains(trans.type)) {
        expense += trans.amount;
      }
    }

    double totalFlow = income + expense;
    double incomePercent = totalFlow == 0 ? 0 : (income / totalFlow) * 100;
    double expensePercent = totalFlow == 0 ? 0 : (expense / totalFlow) * 100;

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
          "Analytics & Reports",
          style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. SMART FILTER TABS
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterTab("All Time"),
                  const SizedBox(width: 10),
                  _buildFilterTab("This Month"),
                  const SizedBox(width: 10),
                  _buildFilterTab("Last Month"),
                  const SizedBox(width: 10),
                  ActionChip(
                    label: Text(
                      _selectedFilter == "Custom" && _selectedDateRange != null
                          ? "${DateFormat('dd MMM').format(_selectedDateRange!.start)} - ${DateFormat('dd MMM').format(_selectedDateRange!.end)}"
                          : "Custom Range",
                    ),
                    avatar: Icon(
                      Icons.calendar_month,
                      size: 16,
                      color: _selectedFilter == "Custom"
                          ? Colors.white
                          : darkGreen,
                    ),
                    backgroundColor: _selectedFilter == "Custom"
                        ? darkGreen
                        : Colors.white,
                    labelStyle: TextStyle(
                      color: _selectedFilter == "Custom"
                          ? Colors.white
                          : darkGreen,
                      fontWeight: FontWeight.bold,
                    ),
                    side: BorderSide(color: darkGreen.withOpacity(0.2)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    onPressed: _pickDateRange,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // 2. GENERAL OVERVIEW (Static Data)
            // These don't change with date filter usually (Current State)
            Row(
              children: [
                _buildStatCard(
                  "Total Members",
                  "${memberProvider.members.length}",
                  Icons.groups,
                  Colors.blue,
                ),
                const SizedBox(width: 15),
                _buildStatCard(
                  "Active Loans Amount",
                  "৳${loanProvider.totalActiveLoanAmount.toStringAsFixed(0)}",
                  Icons.pending_actions,
                  Colors.orange,
                ),
              ],
            ),

            const SizedBox(height: 25),

            // 3. FILTERED NET PROFIT CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [darkGreen, const Color(0xFF1E5F61)],
                ),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Net Cash Flow ($_selectedFilter)",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      Icon(
                        Icons.filter_list,
                        color: Colors.white.withOpacity(0.5),
                        size: 16,
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "৳ ${(income - expense).toStringAsFixed(0)}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  // Mini Progress Bar
                  Row(
                    children: [
                      const Icon(
                        Icons.arrow_circle_up_rounded,
                        color: Colors.greenAccent,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        "In: ৳${income.toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.arrow_circle_down_rounded,
                        color: Colors.redAccent,
                        size: 16,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        "Out: ৳${expense.toStringAsFixed(0)}",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 4. PIE CHART (Dynamic)
            Text(
              "Cash Flow Analysis",
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            if (totalFlow == 0)
              Center(
                child: Text(
                  "No transactions found for this period.",
                  style: TextStyle(color: Colors.grey[400]),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: SizedBox(
                        height: 200,
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 40,
                            sections: [
                              PieChartSectionData(
                                color: incomeColor,
                                value: incomePercent,
                                title: '${incomePercent.toStringAsFixed(0)}%',
                                radius: 45,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              PieChartSectionData(
                                color: expenseColor,
                                value: expensePercent,
                                title: '${expensePercent.toStringAsFixed(0)}%',
                                radius: 45,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLegendItem(
                            "Total Income",
                            incomeColor,
                            "৳${income.toStringAsFixed(0)}",
                          ),
                          const SizedBox(height: 20),
                          _buildLegendItem(
                            "Total Expense",
                            expenseColor,
                            "৳${expense.toStringAsFixed(0)}",
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 30),

            // 5. STATUS
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: (income - expense) >= 0
                    ? Colors.green.shade50
                    : Colors.red.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: (income - expense) >= 0
                      ? Colors.green.shade200
                      : Colors.red.shade200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    (income - expense) >= 0
                        ? Icons.trending_up
                        : Icons.trending_down,
                    color: (income - expense) >= 0 ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      (income - expense) >= 0
                          ? "Great! You are in profit for this period."
                          : "Alert: Spending is higher than income.",
                      style: TextStyle(
                        color: (income - expense) >= 0
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- WIDGETS ---

  Widget _buildFilterTab(String title) {
    bool isSelected = _selectedFilter == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? darkGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: darkGreen.withOpacity(0.1)),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(color: Colors.grey[500], fontSize: 11),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: TextStyle(
                color: darkGreen,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String title, Color color, String amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(color: Colors.grey[600], fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: TextStyle(
            color: darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
