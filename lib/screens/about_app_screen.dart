import 'package:flutter/material.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Premium Colors
    final Color darkGreen = const Color(0xFF0F3D3E);
    final Color goldColor = const Color(0xFFD4AF37);
    final Color bgColor = const Color(0xFFF2F4F8);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "About App",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. App Logo & Header Area
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 60),
              decoration: BoxDecoration(
                color: darkGreen,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  // Logo with Gold Ring
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: goldColor, width: 4),
                      color: Colors.white,
                    ),
                    child: Icon(
                      Icons.account_balance_rounded,
                      size: 60,
                      color: darkGreen,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "AR Rahman Foundation",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Version 2.0.0",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            // 2. Info Cards
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildInfoCard(
                    icon: Icons.info_outline_rounded,
                    title: "About Us",
                    content:
                        "AR Rahman Foundation is a non-profit organization dedicated to social welfare. This application is designed to manage our members, donations, loans, and expenses efficiently and transparently.",
                  ),
                  const SizedBox(height: 20),
                  _buildInfoCard(
                    icon: Icons.code_rounded,
                    title: "Developed By",
                    content:
                        "This Application is Proudly Developed by the Technical Team of Crimon Tech, with a focus on security, usability, and modern design principles."
                        "\n\nEmail: support@crimontech.com\nWebsite: www.crimontech.com\nPhone: +880 1911863256",
                  ),
                  const SizedBox(height: 20),
                  _buildInfoCard(
                    icon: Icons.contact_support_outlined,
                    title: "Contact & Support",
                    content:
                        "Email: support@arfoundation.com\nWebsite: www.arfoundation.com\nPhone: +880 1601863257",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            // Copyright
            Text(
              "© 2025 AR Rahman Foundation. All Rights Reserved.",
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    final Color darkGreen = const Color(0xFF0F3D3E);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: darkGreen, size: 24),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  color: darkGreen,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            content,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
