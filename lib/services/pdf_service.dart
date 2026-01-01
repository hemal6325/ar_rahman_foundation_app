import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:intl/intl.dart';
import '../models/loan_model.dart';
import '../models/member_model.dart';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  // ==========================================
  // ==========================================
  // 2. ACTIVE LOAN REPORT (Fixed: Only Due > 0)
  // ==========================================
  Future<void> generateActiveLoanReport(List<LoanModel> loans) async {
    final doc = pw.Document();
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    // 1. FILTER LOGIC: Strict Check
    final activeLoans = loans.where((l) {
      double due = l.principalAmount - l.paidAmount;

      // শর্ত: ১. লোন অ্যাপ্রুভ হতে হবে
      // ২. রিজেক্ট হওয়া যাবে না
      // ৩. অবশ্যই বকেয়া টাকা ০ এর বেশি হতে হবে (due > 0)
      return l.isApproved == true && l.isRejected == false && due > 0;
    }).toList();

    // 2. CALCULATE TOTALS
    double totalPrincipal = 0;
    double totalDue = 0;

    for (var loan in activeLoans) {
      totalPrincipal += loan.principalAmount;
      totalDue += (loan.principalAmount - loan.paidAmount);
    }

    // 3. BUILD PDF
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            _buildHeader(fontBold, "Active Loan Report"),
            pw.SizedBox(height: 20),

            // Summary Box
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryItem(
                    "Active Loans",
                    "${activeLoans.length}",
                    fontBold,
                  ),
                  _buildSummaryItem(
                    "Total Disbursed",
                    _formatCurrency(totalPrincipal),
                    fontBold,
                  ),
                  _buildSummaryItem(
                    "Market Exposure",
                    _formatCurrency(totalDue),
                    fontBold,
                    isRed: true,
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Table
            if (activeLoans.isEmpty)
              pw.Center(
                child: pw.Text(
                  "No active loans found in the market.",
                  style: const pw.TextStyle(color: PdfColors.green),
                ),
              )
            else
              pw.Table.fromTextArray(
                headers: [
                  'Member Name',
                  'Req. Date',
                  'Principal',
                  'Paid',
                  'Due',
                ],
                headerStyle: pw.TextStyle(
                  font: fontBold,
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                ),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.teal),
                cellStyle: pw.TextStyle(font: font, fontSize: 10),
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.center,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                  4: pw.Alignment.centerRight,
                },
                data: activeLoans.map((loan) {
                  double due = loan.principalAmount - loan.paidAmount;
                  return [
                    loan.memberName,
                    DateFormat('dd-MM-yy').format(loan.requestDate),
                    _formatCurrency(loan.principalAmount),
                    _formatCurrency(loan.paidAmount),
                    _formatCurrency(due),
                  ];
                }).toList(),
              ),

            pw.SizedBox(height: 20),

            // Footer
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  "Generated: ${DateFormat('dd MMM yyyy').format(DateTime.now())}",
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                ),
                pw.Text(
                  "AR Rahman Foundation",
                  style: pw.TextStyle(font: fontBold, fontSize: 12),
                ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Active_Loans_Report.pdf',
    );
  }

  // ==========================================
  // 2. MEMBER ADMISSION FORM (The Code You Needed)
  // ==========================================
  Future<void> generateAdmissionForm(MemberModel member) async {
    final doc = pw.Document();
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    pw.ImageProvider? profileImage;
    if (member.profileImage.isNotEmpty) {
      final file = File(member.profileImage);
      if (await file.exists()) {
        final imageBytes = await file.readAsBytes();
        profileImage = pw.MemoryImage(imageBytes);
      }
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "AR RAHMAN FOUNDATION",
                        style: pw.TextStyle(
                          font: fontBold,
                          fontSize: 20,
                          color: PdfColors.green900,
                        ),
                      ),
                      pw.Text(
                        "Empowering Communities",
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey,
                        ),
                      ),
                      pw.SizedBox(height: 5),
                      pw.Text(
                        "Uttara, Dhaka, Bangladesh",
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                      pw.Text(
                        "Mobile: 017xxxxxxxx",
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                  pw.Container(
                    width: 80,
                    height: 100,
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey),
                    ),
                    child: profileImage != null
                        ? pw.Image(profileImage, fit: pw.BoxFit.cover)
                        : pw.Center(
                            child: pw.Text(
                              "Photo",
                              style: const pw.TextStyle(color: PdfColors.grey),
                            ),
                          ),
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Center(
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(),
                    borderRadius: pw.BorderRadius.circular(5),
                  ),
                  child: pw.Text(
                    "MEMBERSHIP ADMISSION FORM",
                    style: pw.TextStyle(font: fontBold, fontSize: 14),
                  ),
                ),
              ),
              pw.SizedBox(height: 30),

              // Personal Info
              _buildFormSection(fontBold, "Personal Information"),
              pw.SizedBox(height: 10),
              _buildFormRow("Full Name", member.name, font),
              _buildFormRow("Phone Number", member.phone, font),
              _buildFormRow("Blood Group", member.bloodGroup, font),
              _buildFormRow("Profession", member.profession, font),
              _buildFormRow("NID Number", member.nid, font),
              _buildFormRow("Present Address", member.address, font),

              pw.SizedBox(height: 20),

              // Nominee Info
              _buildFormSection(fontBold, "Nominee Information"),
              pw.SizedBox(height: 10),
              _buildFormRow("Nominee Name", member.nomineeName, font),
              _buildFormRow("Relation", member.nomineeRelation, font),
              _buildFormRow("Nominee NID", member.nomineeNid, font),
              _buildFormRow("Nominee Mobile", "N/A", font),

              pw.SizedBox(height: 20),

              // Official Info
              _buildFormSection(fontBold, "Official Use Only"),
              pw.SizedBox(height: 10),
              _buildFormRow(
                "Member ID",
                member.id.substring(0, 6).toUpperCase(),
                font,
              ),
              _buildFormRow(
                "Joining Date",
                DateFormat('dd MMMM yyyy').format(member.joiningDate),
                font,
              ),
              _buildFormRow("Reference By", member.referenceId, font),
              _buildFormRow("Status", "Active Member", font),

              pw.Spacer(),

              // Signatures
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _buildSignatureLine("Member Signature"),
                  _buildSignatureLine("Authority Signature"),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Center(
                child: pw.Text(
                  "This is a computer-generated document.",
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Form_${member.name}.pdf',
    );
  }

  // ==========================================
  // 3. TRANSACTION LEDGER REPORT
  // ==========================================
  Future<void> generateTransactionLedger(
    List<dynamic> allTransactions,
    DateTimeRange range,
  ) async {
    final doc = pw.Document();
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    // 1. FILTER DATA BY DATE RANGE
    final filteredTrans = allTransactions.where((t) {
      return t.date.isAfter(range.start.subtract(const Duration(seconds: 1))) &&
          t.date.isBefore(range.end.add(const Duration(days: 1)));
    }).toList();

    // Sort by Date
    filteredTrans.sort((a, b) => a.date.compareTo(b.date));

    // 2. CALCULATE SUMMARY
    double totalIncome = 0;
    double totalExpense = 0;

    for (var t in filteredTrans) {
      bool isIncome = [
        'deposit',
        'joining_fee',
        'loan_return',
        'profit_return',
        'loan_settlement_income',
      ].contains(t.type);
      if (isIncome) {
        totalIncome += t.amount;
      } else {
        totalExpense += t.amount;
      }
    }

    // 3. BUILD PDF
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            _buildHeader(fontBold, "Transaction Ledger"),
            pw.SizedBox(height: 5),
            pw.Center(
              child: pw.Text(
                "Period: ${DateFormat('dd MMM yyyy').format(range.start)} to ${DateFormat('dd MMM yyyy').format(range.end)}",
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
            ),
            pw.SizedBox(height: 20),

            // Summary Box
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryItem(
                    "Total Income",
                    _formatCurrency(totalIncome),
                    fontBold,
                    isRed: false,
                  ),
                  _buildSummaryItem(
                    "Total Expense",
                    _formatCurrency(totalExpense),
                    fontBold,
                    isRed: true,
                  ),
                  _buildSummaryItem(
                    "Net Cash Flow",
                    _formatCurrency(totalIncome - totalExpense),
                    fontBold,
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Table
            pw.Table.fromTextArray(
              headers: ['Date', 'Description', 'Type', 'Amount'],
              headerStyle: pw.TextStyle(
                font: fontBold,
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
              ),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.teal),
              cellStyle: pw.TextStyle(font: font, fontSize: 9),
              columnWidths: {
                0: const pw.FlexColumnWidth(2),
                1: const pw.FlexColumnWidth(4),
                2: const pw.FlexColumnWidth(2),
                3: const pw.FlexColumnWidth(2),
              },
              data: filteredTrans.map((t) {
                bool isIncome = [
                  'deposit',
                  'joining_fee',
                  'loan_return',
                  'profit_return',
                  'loan_settlement_income',
                ].contains(t.type);
                return [
                  DateFormat('dd-MM-yy').format(t.date),
                  t.description.length > 25
                      ? "${t.description.substring(0, 25)}..."
                      : t.description,
                  t.type.replaceAll('_', ' ').toUpperCase(),
                  isIncome
                      ? "+${_formatCurrency(t.amount)}"
                      : "-${_formatCurrency(t.amount)}",
                ];
              }).toList(),
            ),

            pw.SizedBox(height: 20),

            // Footer
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  "Records: ${filteredTrans.length}",
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey,
                  ),
                ),
                pw.Text(
                  "AR Rahman Foundation",
                  style: pw.TextStyle(font: fontBold, fontSize: 12),
                ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Ledger_${DateFormat('ddMMyy').format(range.start)}.pdf',
    );
  }

  // ==========================================
  // 4. PROFIT & LOSS STATEMENT
  // ==========================================
  Future<void> generateProfitLossStatement(
    List<dynamic> allTransactions,
    DateTimeRange range,
  ) async {
    final doc = pw.Document();
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    // 1. FILTER DATA
    final filteredTrans = allTransactions.where((t) {
      return t.date.isAfter(range.start.subtract(const Duration(seconds: 1))) &&
          t.date.isBefore(range.end.add(const Duration(days: 1)));
    }).toList();

    // 2. CATEGORIZE & CALCULATE
    double totalIncome = 0;
    double totalExpense = 0;

    // Breakdown Maps (খাত অনুযায়ী হিসাব)
    Map<String, double> incomeBreakdown = {};
    Map<String, double> expenseBreakdown = {};

    for (var t in filteredTrans) {
      String typeName = t.type.replaceAll('_', ' ').toUpperCase();
      bool isIncome = [
        'deposit',
        'joining_fee',
        'loan_return',
        'profit_return',
        'loan_settlement_income',
      ].contains(t.type);

      if (isIncome) {
        totalIncome += t.amount;
        incomeBreakdown[typeName] = (incomeBreakdown[typeName] ?? 0) + t.amount;
      } else {
        totalExpense += t.amount;
        expenseBreakdown[typeName] =
            (expenseBreakdown[typeName] ?? 0) + t.amount;
      }
    }

    double netProfit = totalIncome - totalExpense;

    // 3. BUILD PDF
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            _buildHeader(fontBold, "Profit & Loss Statement"),
            pw.SizedBox(height: 5),
            pw.Center(
              child: pw.Text(
                "Period: ${DateFormat('dd MMM yyyy').format(range.start)} - ${DateFormat('dd MMM yyyy').format(range.end)}",
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
            ),
            pw.SizedBox(height: 30),

            // NET RESULT CARD
            pw.Container(
              padding: const pw.EdgeInsets.all(15),
              decoration: pw.BoxDecoration(
                color: netProfit >= 0 ? PdfColors.green50 : PdfColors.red50,
                border: pw.Border.all(
                  color: netProfit >= 0 ? PdfColors.green : PdfColors.red,
                ),
                borderRadius: pw.BorderRadius.circular(5),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    "NET ${netProfit >= 0 ? 'PROFIT' : 'LOSS'}",
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 16,
                      color: netProfit >= 0
                          ? PdfColors.green900
                          : PdfColors.red900,
                    ),
                  ),
                  pw.Text(
                    _formatCurrency(netProfit),
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 20,
                      color: netProfit >= 0
                          ? PdfColors.green900
                          : PdfColors.red900,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 30),

            // INCOME SECTION
            pw.Text(
              "INCOME BREAKDOWN",
              style: pw.TextStyle(
                font: fontBold,
                fontSize: 12,
                color: PdfColors.grey700,
              ),
            ),
            pw.Divider(thickness: 0.5),
            ...incomeBreakdown.entries.map(
              (e) => _buildPdfRow(e.key, _formatCurrency(e.value), false),
            ),
            pw.Divider(),
            _buildPdfRow("TOTAL INCOME", _formatCurrency(totalIncome), true),

            pw.SizedBox(height: 30),

            // EXPENSE SECTION
            pw.Text(
              "EXPENSE BREAKDOWN",
              style: pw.TextStyle(
                font: fontBold,
                fontSize: 12,
                color: PdfColors.grey700,
              ),
            ),
            pw.Divider(thickness: 0.5),
            ...expenseBreakdown.entries.map(
              (e) => _buildPdfRow(e.key, _formatCurrency(e.value), false),
            ),
            pw.Divider(),
            _buildPdfRow("TOTAL EXPENSE", _formatCurrency(totalExpense), true),

            pw.Spacer(),

            // Footer
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildSignatureLine("Treasurer"),
                _buildSignatureLine("President"),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Center(
              child: pw.Text(
                "Generated by AR Rahman Foundation System",
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey),
              ),
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'ProfitLoss_${DateFormat('MMM_yyyy').format(range.start)}.pdf',
    );
  }

  // Helper for P&L Rows
  pw.Widget _buildPdfRow(String label, String value, bool isBold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 5. DUE / DEFAULTERS LIST REPORT (Fixed Logic)
  // ==========================================
  Future<void> generateDueListReport(List<LoanModel> loans) async {
    final doc = pw.Document();
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    // 1. FILTER DEFAULTERS (যাদের আসলেই টাকা বাকি আছে)
    final dueLoans = loans.where((l) {
      double due = l.principalAmount - l.paidAmount;

      return l.isApproved == true &&
          l.isRejected == false &&
          // l.isFullyPaid == false && // এটা বাদ দিলাম, কারণ অনেক সময় ডাটাবেসে এটা আপডেট হতে দেরি হতে পারে
          due > 0; // 🔥 আসল লজিক: যাদের বকেয়া ০ এর বেশি, শুধু তারাই আসবে
    }).toList();

    // 2. CALCULATE TOTAL DUE
    double totalDueAmount = 0;
    for (var loan in dueLoans) {
      totalDueAmount += (loan.principalAmount - loan.paidAmount);
    }

    // 3. BUILD PDF
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  "AR RAHMAN FOUNDATION",
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 18,
                    color: PdfColors.green900,
                  ),
                ),
                pw.Text(
                  "Official Document Center",
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey,
                  ),
                ),
                pw.SizedBox(height: 10),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.red50,
                    border: pw.Border.all(color: PdfColors.red),
                  ),
                  child: pw.Text(
                    "DEFAULTERS / DUE LIST",
                    style: pw.TextStyle(
                      font: fontBold,
                      fontSize: 14,
                      color: PdfColors.red900,
                    ),
                  ),
                ),
              ],
            ),

            pw.SizedBox(height: 20),

            // Summary Box (Warning Style)
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.red200),
                color: PdfColors.red50,
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildSummaryItem(
                    "Total Defaulters",
                    "${dueLoans.length}",
                    fontBold,
                    isRed: true,
                  ),
                  _buildSummaryItem(
                    "Total Due Amount",
                    _formatCurrency(totalDueAmount),
                    fontBold,
                    isRed: true,
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Table
            if (dueLoans.isEmpty)
              pw.Center(
                child: pw.Text(
                  "No defaulters found! Everyone has paid.",
                  style: const pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.green,
                  ),
                ),
              )
            else
              pw.Table.fromTextArray(
                headers: [
                  'Member Name',
                  'Loan Date',
                  'Took',
                  'Paid',
                  'Due Amount',
                ],
                headerStyle: pw.TextStyle(
                  font: fontBold,
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColors.red700,
                ),
                cellStyle: pw.TextStyle(font: font, fontSize: 10),
                cellAlignments: {
                  0: pw.Alignment.centerLeft,
                  1: pw.Alignment.center,
                  2: pw.Alignment.centerRight,
                  3: pw.Alignment.centerRight,
                  4: pw.Alignment.centerRight,
                },
                data: dueLoans.map((loan) {
                  double due = loan.principalAmount - loan.paidAmount;
                  return [
                    loan.memberName,
                    DateFormat('dd-MM-yy').format(loan.requestDate),
                    _formatCurrency(loan.principalAmount),
                    _formatCurrency(loan.paidAmount),
                    _formatCurrency(due), // This will always be > 0 now
                  ];
                }).toList(),
              ),

            pw.SizedBox(height: 20),

            // Footer
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  "Generated: ${DateFormat('dd MMM yyyy').format(DateTime.now())}",
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                ),
                pw.Text(
                  "Action Required: Immediate Follow-up",
                  style: pw.TextStyle(
                    font: fontBold,
                    fontSize: 10,
                    color: PdfColors.red,
                  ),
                ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Due_List_${DateFormat('ddMMyy').format(DateTime.now())}.pdf',
    );
  }

  // ==========================================
  // 6. MEMBER LIST REPORT
  // ==========================================
  Future<void> generateMemberListReport(List<MemberModel> members) async {
    final doc = pw.Document();
    final font = await PdfGoogleFonts.robotoRegular();
    final fontBold = await PdfGoogleFonts.robotoBold();

    // 1. SORT ALPHABETICALLY (Optional)
    members.sort((a, b) => a.name.compareTo(b.name));

    // 2. BUILD PDF
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            _buildHeader(fontBold, "Registered Member List"),
            pw.SizedBox(height: 20),

            // Summary Box
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  _buildSummaryItem(
                    "Total Members",
                    "${members.length}",
                    fontBold,
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // Table
            pw.Table.fromTextArray(
              headers: ['ID', 'Name', 'Phone', 'Joined', 'Savings'],
              headerStyle: pw.TextStyle(
                font: fontBold,
                color: PdfColors.white,
                fontWeight: pw.FontWeight.bold,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.blue700,
              ),
              cellStyle: pw.TextStyle(font: font, fontSize: 10),
              columnWidths: {
                0: const pw.FlexColumnWidth(1.5), // ID
                1: const pw.FlexColumnWidth(3), // Name
                2: const pw.FlexColumnWidth(2.5), // Phone
                3: const pw.FlexColumnWidth(2), // Date
                4: const pw.FlexColumnWidth(2), // Savings
              },
              data: members.map((m) {
                return [
                  m.id.substring(0, 6).toUpperCase(),
                  m.name,
                  m.phone,
                  DateFormat('dd-MM-yy').format(m.joiningDate),
                  _formatCurrency(m.totalDeposit), // Showing their savings too
                ];
              }).toList(),
            ),

            pw.SizedBox(height: 20),

            // Footer
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  "Generated: ${DateFormat('dd MMM yyyy').format(DateTime.now())}",
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey),
                ),
                pw.Text(
                  "AR Rahman Foundation",
                  style: pw.TextStyle(font: fontBold, fontSize: 12),
                ),
              ],
            ),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
      name: 'Member_List_${DateFormat('ddMMyy').format(DateTime.now())}.pdf',
    );
  }

  // ==========================================
  // 3. SHARED HELPER WIDGETS (Class Level)
  // ==========================================

  pw.Widget _buildHeader(pw.Font fontBold, String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          "AR RAHMAN FOUNDATION",
          style: pw.TextStyle(
            font: fontBold,
            fontSize: 18,
            color: PdfColors.green900,
          ),
        ),
        pw.Text(
          "Official Document Center",
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey),
        ),
        pw.SizedBox(height: 10),
        pw.Text(
          title,
          style: pw.TextStyle(
            font: fontBold,
            fontSize: 14,
            decoration: pw.TextDecoration.underline,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildSummaryItem(
    String label,
    String value,
    pw.Font font, {
    bool isRed = false,
  }) {
    return pw.Column(
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(
            font: font,
            fontSize: 12,
            color: isRed ? PdfColors.red : PdfColors.black,
          ),
        ),
      ],
    );
  }

  String _formatCurrency(double amount) {
    return "${amount.toStringAsFixed(0)}";
  }

  // --- NEW HELPERS FOR ADMISSION FORM ---

  pw.Widget _buildFormSection(pw.Font fontBold, String title) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(5),
      color: PdfColors.grey200,
      child: pw.Text(title, style: pw.TextStyle(font: fontBold, fontSize: 12)),
    );
  }

  pw.Widget _buildFormRow(String label, String value, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 120,
            child: pw.Text(
              "$label :",
              style: pw.TextStyle(
                font: font,
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 2),
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.grey, width: 0.5),
                ),
              ),
              child: pw.Text(
                value,
                style: pw.TextStyle(font: font, fontSize: 11),
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSignatureLine(String label) {
    return pw.Column(
      children: [
        pw.Container(width: 120, height: 1, color: PdfColors.black),
        pw.SizedBox(height: 5),
        pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
      ],
    );
  }
}
