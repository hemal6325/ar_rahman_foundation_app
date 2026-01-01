import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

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
          "Privacy Policy",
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
              _buildHeader("Privacy Policy for AR Rahman Foundation"),
              const SizedBox(height: 10),
              const Text(
                "Last updated: December 12, 2025",
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 20),

              _buildSection(
                "1. Introduction",
                "Welcome to the AR Rahman Foundation app. We respect your privacy and are committed to protecting your personal data. This privacy policy will inform you as to how we look after your personal data when you visit our application.",
              ),

              _buildSection(
                "2. Data We Collect",
                "We may collect, use, store and transfer different kinds of personal data about you which we have grouped together follows:\n• Identity Data (Name, NID)\n• Contact Data (Phone, Address)\n• Financial Data (Transaction History, Loan Records)",
              ),

              _buildSection(
                "3. How We Use Your Data",
                "We will only use your personal data when the law allows us to. Most commonly, we will use your personal data in the following circumstances:\n• To manage your membership account.\n• To process your deposits and loan requests.\n• To improve our app functionality.",
              ),

              _buildSection(
                "4. Data Security",
                "We have put in place appropriate security measures to prevent your personal data from being accidentally lost, used or accessed in an unauthorized way, altered or disclosed.",
              ),

              _buildSection(
                "5. Contact Us",
                "If you have any questions about this privacy policy, please contact us at:\nEmail: support@arfoundation.com",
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
