import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/pdf_service.dart';
import '../../providers/loan_provider.dart';

class ActiveLoanScreen extends StatefulWidget {
  const ActiveLoanScreen({super.key});

  @override
  State<ActiveLoanScreen> createState() => _ActiveLoanScreenState();
}

class _ActiveLoanScreenState extends State<ActiveLoanScreen> {
  bool _isGenerating = false;

  // Premium Colors
  final Color darkGreen = const Color(0xFF0F3D3E);
  final Color goldColor = const Color(0xFFD4AF37);
  final Color bgColor = const Color(0xFFF8F9FD);
  final Color iconColor = const Color(0xFFFFA726); // Orange for Loans

  // --- LOGIC: GENERATE PDF ---
  Future<void> _generatePdf() async {
    setState(() => _isGenerating = true);

    try {
      final loanProvider = Provider.of<LoanProvider>(context, listen: false);

      // Ensure data is loaded
      if (loanProvider.loans.isEmpty) {
        await loanProvider.fetchLoans();
      }

      final pdfService = PdfService();
      await pdfService.generateActiveLoanReport(loanProvider.loans);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => _isGenerating = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,

      // 1. APP BAR
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Active Loan Report",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 2. INSTRUCTION CARD
            Container(
              padding: const EdgeInsets.all(20),
              width: double.infinity,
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
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.request_quote_rounded,
                      size: 40,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Market Exposure",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Generate a detailed report of all currently active loans and calculate total outstanding market money.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // 3. GENERATE BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isGenerating ? null : _generatePdf,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey[300],
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: _isGenerating
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.picture_as_pdf_rounded, color: goldColor),
                          const SizedBox(width: 10),
                          const Text(
                            "GENERATE LOAN REPORT",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
