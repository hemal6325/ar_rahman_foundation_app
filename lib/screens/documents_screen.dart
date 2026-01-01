import '../services/pdf_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/loan_provider.dart';
import 'reports/profit_loss_screen.dart';
import 'reports/active_loan_screen.dart';
import 'reports/member_report_screen.dart';
import 'reports/admission_form_screen.dart';
import 'reports/transaction_ledger_screen.dart';
import 'reports/due_list_screen.dart'; // 🔥 এই লাইনটি মিসিং ছিল

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Premium Colors
    final Color darkGreen = const Color(0xFF0F3D3E);
    final Color goldColor = const Color(0xFFD4AF37);
    final Color bgColor = const Color(0xFFF8F9FD);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Document Center",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Generate Reports & Forms",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              "Select a category to generate official PDF",
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            ),
            const SizedBox(height: 25),

            // GRID VIEW OF DOCUMENTS
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.1,
              children: [
                _buildDocCard(
                  context,
                  "Admission Form",
                  Icons.person_pin_outlined,
                  Colors.teal,
                  () {
                    // 🔥 ওপেন করুন নতুন পেজ
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdmissionFormScreen(),
                      ),
                    );
                  },
                ),
                _buildDocCard(
                  context,
                  "Transaction Ledger",
                  Icons.receipt_long_outlined,
                  Colors.purple,
                  () {
                    // 🔥 ওপেন করুন নতুন পেজ
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TransactionLedgerScreen(),
                      ),
                    );
                  },
                ),
                _buildDocCard(
                  context,
                  "Profit & Loss",
                  Icons.analytics_outlined,
                  Colors.green,
                  () {
                    // 🔥 নতুন পেজে নিয়ে যান
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfitLossScreen(),
                      ),
                    );
                  },
                ),
                _buildDocCard(
                  context,
                  "Due / Defaulters",
                  Icons.warning_amber_rounded,
                  Colors.redAccent,
                  () {
                    // 🔥 Open New Page
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DueListScreen()),
                    );
                  },
                ),
                _buildDocCard(
                  context,
                  "Active Loans",
                  Icons.request_quote_outlined,
                  Colors.orange,
                  () {
                    // 🔥 নতুন পেজে নিয়ে যান
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ActiveLoanScreen(),
                      ),
                    );
                  },
                ),
                _buildDocCard(
                  context,
                  "Member List",
                  Icons.groups_outlined,
                  Colors.blue,
                  () {
                    // 🔥 Open New Page
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MemberReportScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPER: DOCUMENT CARD ---
  Widget _buildDocCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 15),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              "Tap to generate",
              style: TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("$feature - Logic coming next!")));
  }
}
