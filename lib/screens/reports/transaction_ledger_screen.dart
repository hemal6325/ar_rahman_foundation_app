import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/pdf_service.dart';
import '../../providers/transaction_provider.dart';

class TransactionLedgerScreen extends StatefulWidget {
  const TransactionLedgerScreen({super.key});

  @override
  State<TransactionLedgerScreen> createState() =>
      _TransactionLedgerScreenState();
}

class _TransactionLedgerScreenState extends State<TransactionLedgerScreen> {
  DateTimeRange? _selectedDateRange;
  bool _isGenerating = false;

  // Premium Colors
  final Color darkGreen = const Color(0xFF0F3D3E);
  final Color goldColor = const Color(0xFFD4AF37);
  final Color bgColor = const Color(0xFFF8F9FD);

  // --- LOGIC: PICK DATE ---
  void _pickDateRange() async {
    final picked = await showDateRangePicker(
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
      setState(() => _selectedDateRange = picked);
    }
  }

  // --- LOGIC: GENERATE PDF ---
  Future<void> _generatePdf() async {
    if (_selectedDateRange == null) return;

    setState(() => _isGenerating = true);

    try {
      final transProvider = Provider.of<TransactionProvider>(
        context,
        listen: false,
      );

      // Ensure data is loaded
      if (transProvider.transactions.isEmpty) {
        await transProvider.fetchDashboardData();
      }

      final pdfService = PdfService();
      await pdfService.generateTransactionLedger(
        transProvider.transactions,
        _selectedDateRange!,
      );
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
          "Transaction Ledger",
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
                      color: Colors.purple.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.date_range_rounded,
                      size: 40,
                      color: Colors.purple,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Select Date Range",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Choose a start and end date to generate a detailed report of all income and expenses.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 3. DATE PICKER BUTTON
            GestureDetector(
              onTap: _pickDateRange,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: _selectedDateRange != null
                        ? darkGreen
                        : Colors.grey.shade300,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: _selectedDateRange != null
                              ? darkGreen
                              : Colors.grey,
                        ),
                        const SizedBox(width: 15),
                        Text(
                          _selectedDateRange == null
                              ? "Tap to select dates"
                              : "${DateFormat('dd MMM yyyy').format(_selectedDateRange!.start)}  -  ${DateFormat('dd MMM yyyy').format(_selectedDateRange!.end)}",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: _selectedDateRange != null
                                ? Colors.black87
                                : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: Colors.grey[400],
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            // 4. GENERATE BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _selectedDateRange == null || _isGenerating
                    ? null
                    : _generatePdf,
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
                          Icon(
                            Icons.picture_as_pdf_rounded,
                            color: _selectedDateRange == null
                                ? Colors.grey
                                : goldColor,
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            "GENERATE LEDGER PDF",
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
