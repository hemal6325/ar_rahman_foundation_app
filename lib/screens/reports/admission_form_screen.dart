import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/member_model.dart';
import '../../services/pdf_service.dart';
import '../../providers/member_provider.dart';

class AdmissionFormScreen extends StatefulWidget {
  const AdmissionFormScreen({super.key});

  @override
  State<AdmissionFormScreen> createState() => _AdmissionFormScreenState();
}

class _AdmissionFormScreenState extends State<AdmissionFormScreen> {
  MemberModel? _selectedMember;
  bool _isGenerating = false;

  // Premium Colors
  final Color darkGreen = const Color(0xFF0F3D3E);
  final Color goldColor = const Color(0xFFD4AF37);
  final Color bgColor = const Color(0xFFF8F9FD);

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => Provider.of<MemberProvider>(context, listen: false).fetchMembers(),
    );
  }

  // --- LOGIC: GENERATE PDF ---
  // --- LOGIC: GENERATE PDF ---
  Future<void> _generatePdf() async {
    if (_selectedMember == null) return;

    setState(() => _isGenerating = true);

    try {
      final pdfService = PdfService();

      // 🔥 এই লাইনটি আন-কমেন্ট (Uncomment) করুন এবং চালু করুন
      await pdfService.generateAdmissionForm(_selectedMember!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Form Generated Successfully!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => _isGenerating = false);
  }

  @override
  Widget build(BuildContext context) {
    final memberProvider = Provider.of<MemberProvider>(context);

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
          "Generate Admission Form",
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
                      color: goldColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_search_rounded,
                      size: 40,
                      color: goldColor,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Select a Member",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Choose a member from the list to generate their official admission form.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 3. MEMBER SELECTION DROPDOWN
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: darkGreen.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<MemberModel>(
                  value: _selectedMember,
                  hint: Row(
                    children: [
                      Icon(Icons.person_outline, color: Colors.grey[600]),
                      const SizedBox(width: 10),
                      Text(
                        "Select Member Name",
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  isExpanded: true,
                  icon: Icon(Icons.arrow_drop_down_circle, color: darkGreen),
                  items: memberProvider.members.map((member) {
                    return DropdownMenuItem(
                      value: member,
                      child: Text(
                        member.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedMember = val),
                ),
              ),
            ),

            const Spacer(),

            // 4. GENERATE BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _selectedMember == null || _isGenerating
                    ? null
                    : _generatePdf,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen, // Button color matches App Theme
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
                            color: _selectedMember == null
                                ? Colors.grey
                                : goldColor,
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            "GENERATE FORM PDF",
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
