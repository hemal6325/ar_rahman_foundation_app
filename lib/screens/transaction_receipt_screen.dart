import 'package:pdf/pdf.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import 'package:pdf/widgets.dart' as pw; // PDF widgets
import 'package:printing/printing.dart'; // Printing logic

class TransactionReceiptScreen extends StatelessWidget {
  final TransactionModel transaction;

  const TransactionReceiptScreen({super.key, required this.transaction});

  // --- LOGIC: GENERATE PDF ---
  Future<void> _printReceipt() async {
    final doc = pw.Document();

    // Formatting Data
    final date = DateFormat('dd MMM yyyy, hh:mm a').format(transaction.date);
    final amount = "TK ${transaction.amount.toStringAsFixed(0)}";
    final isIncome = [
      'deposit',
      'joining_fee',
      'loan_return',
      'profit_return',
      'loan_settlement_income',
    ].contains(transaction.type);
    final typeStr = transaction.type.replaceAll('_', ' ').toUpperCase();

    // Define PDF Page Layout
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a6, // রিসিটের সাইজ (ছোট পেজ)
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // Header
              pw.Text(
                "AR RAHMAN FOUNDATION",
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              pw.Text(
                "Official Transaction Receipt",
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 20),

              // Amount Circle
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(
                    color: isIncome ? PdfColors.green : PdfColors.red,
                    width: 2,
                  ),
                  shape: pw.BoxShape.circle,
                ),
                child: pw.Text(
                  isIncome ? "+" : "-",
                  style: pw.TextStyle(
                    fontSize: 20,
                    color: isIncome ? PdfColors.green : PdfColors.red,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 5),
              pw.Text(
                amount,
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blueGrey900,
                ),
              ),
              pw.Text(
                isIncome ? "Payment Received" : "Payment Out",
                style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey),
              ),

              pw.Divider(height: 30, thickness: 0.5),

              // Details
              _buildPdfRow("Date", date),
              pw.SizedBox(height: 8),
              _buildPdfRow(
                "Trx ID",
                transaction.id.substring(0, 8).toUpperCase(),
              ),
              pw.SizedBox(height: 8),
              _buildPdfRow("Type", typeStr),
              pw.SizedBox(height: 8),
              if (transaction.memberName.isNotEmpty) ...[
                _buildPdfRow("Member", transaction.memberName),
                pw.SizedBox(height: 8),
              ],
              pw.Divider(height: 20, thickness: 0.5),

              // Description
              pw.Text(
                "Description",
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                transaction.description,
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 12,
                ),
              ),

              pw.Spacer(),

              // Footer
              pw.Text(
                "Authorized Signature",
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
              ),
              pw.SizedBox(height: 5),
              pw.Container(height: 1, width: 100, color: PdfColors.grey400),
              pw.SizedBox(height: 10),
              pw.Text(
                "Thank you for being with us.",
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
              ),
            ],
          );
        },
      ),
    );

    // Open Print/Save Dialog
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Receipt_${transaction.id.substring(0, 6)}.pdf',
    );
  }

  // Helper for PDF Row
  pw.Widget _buildPdfRow(String label, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // Colors
    final Color darkGreen = const Color(0xFF0F3D3E);
    final Color goldColor = const Color(0xFFD4AF37);
    final Color bgColor = const Color(0xFFF2F4F8);

    bool isIncome = [
      'deposit',
      'joining_fee',
      'loan_return',
      'profit_return',
      'loan_settlement_income',
    ].contains(transaction.type);

    return Scaffold(
      backgroundColor: darkGreen,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Transaction Receipt",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // SCREEN UI (Visual Only)
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            isIncome
                                ? Icons.check_circle
                                : Icons.arrow_circle_up,
                            color: isIncome ? Colors.green : Colors.red,
                            size: 50,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            isIncome ? "Payment Received" : "Payment Out",
                            style: TextStyle(
                              color: isIncome ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            "৳ ${transaction.amount.toStringAsFixed(0)}",
                            style: TextStyle(
                              color: darkGreen,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(25),
                      child: Column(
                        children: [
                          _buildScreenRow(
                            "Date",
                            DateFormat('dd MMM yyyy').format(transaction.date),
                          ),
                          const SizedBox(height: 15),
                          _buildScreenRow(
                            "Transaction ID",
                            transaction.id.substring(0, 8).toUpperCase(),
                          ),
                          const SizedBox(height: 15),
                          _buildScreenRow(
                            "Type",
                            transaction.type.toUpperCase().replaceAll('_', ' '),
                          ),
                          if (transaction.memberName.isNotEmpty) ...[
                            const SizedBox(height: 15),
                            _buildScreenRow("Member", transaction.memberName),
                          ],
                          const Divider(height: 30),
                          const Text(
                            "Description",
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            transaction.description,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // 🔥 DOWNLOAD BUTTON (Active)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: _printReceipt, // Calls the PDF function
                  icon: const Icon(Icons.print_rounded),
                  label: const Text(
                    "PRINT / SAVE PDF",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: goldColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScreenRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
