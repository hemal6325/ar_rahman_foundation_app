import 'package:flutter/material.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color darkGreen = const Color(0xFF0F3D3E);
    final Color bgColor = const Color(0xFFF2F4F8);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Terms & Conditions",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader("Terms of Service"),
              const SizedBox(height: 10),
              const Text(
                "Last updated: December 12, 2025",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 20),

              _buildSection(
                "1. Acceptance of Terms",
                "By accessing and using this app, you accept and agree to be bound by the terms and provision of this agreement.",
              ),

              _buildSection(
                "2. User Accounts",
                "To use certain features of the app, you must be a registered member of AR Rahman Foundation. You are responsible for maintaining the confidentiality of your account information.",
              ),

              _buildSection(
                "3. Financial Transactions",
                "All deposits, loans, and expense records are subject to verification by the foundation's admin panel. Any discrepancy must be reported within 7 days.",
              ),

              _buildSection(
                "4. Loan Policy",
                "Loans are disbursed based on the foundation's fund availability and member credibility. Repayment must be made within the agreed timeline to avoid penalties.",
              ),

              _buildSection(
                "5. Termination",
                "We may terminate or suspend access to our service immediately, without prior notice or liability, for any reason whatsoever, including without limitation if you breach the Terms.",
              ),

              _buildSection(
                "6. Changes to Terms",
                "We reserve the right, at our sole discretion, to modify or replace these Terms at any time.",
              ),

              const SizedBox(height: 20),
              Center(
                child: Text(
                  "© 2025 AR Rahman Foundation",
                  style: TextStyle(
                    color: darkGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F3D3E),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
