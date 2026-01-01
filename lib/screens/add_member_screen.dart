import 'dart:io';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/member_provider.dart';
import 'package:image_picker/image_picker.dart'; // Ensure this package is in pubspec.yaml

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  // --- CONTROLLERS ---
  // Personal
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _nidController = TextEditingController();
  final _professionController = TextEditingController();

  // Nominee
  final _nomineeNameController = TextEditingController();
  final _nomineeRelationController = TextEditingController();
  final _nomineeAddressController = TextEditingController();
  final _nomineeNidController = TextEditingController();
  final _nomineeProfessionController = TextEditingController();

  // Official
  final _referenceController = TextEditingController();
  final _joiningFeeController = TextEditingController();

  // State Variables
  String _selectedBloodGroup = 'A+';
  DateTime _selectedDate = DateTime.now();
  File? _pickedImage;
  bool _isLoading = false;

  // Lists & Colors
  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];
  final Color darkGreen = const Color(0xFF0F3D3E);
  final Color goldColor = const Color(0xFFD4AF37);
  final Color bgColor = const Color(0xFFF8F9FD);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _nidController.dispose();
    _professionController.dispose();
    _nomineeNameController.dispose();
    _nomineeRelationController.dispose();
    _nomineeAddressController.dispose();
    _nomineeNidController.dispose();
    _nomineeProfessionController.dispose();
    _referenceController.dispose();
    _joiningFeeController.dispose();
    super.dispose();
  }

  // --- LOGIC: IMAGE PICKER ---
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _pickedImage = File(image.path);
      });
    }
  }

  // --- LOGIC: DATE PICKER ---
  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(
          context,
        ).copyWith(colorScheme: ColorScheme.light(primary: darkGreen)),
        child: child!,
      ),
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() => _selectedDate = pickedDate);
    });
  }

  // --- LOGIC: SUBMIT ---
  Future<void> _submitData() async {
    // Basic Validation
    if (_nameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _nidController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name, Phone and NID are required!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await Provider.of<MemberProvider>(context, listen: false).addMember(
        // Personal
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        address: _addressController.text.trim(),
        nid: _nidController.text.trim(),
        profession: _professionController.text.trim(),
        bloodGroup: _selectedBloodGroup,
        imagePath: _pickedImage?.path,

        // Nominee
        nomineeName: _nomineeNameController.text.trim(),
        nomineeRelation: _nomineeRelationController.text.trim(),
        nomineeAddress: _nomineeAddressController.text.trim(),
        nomineeNid: _nomineeNidController.text.trim(),
        nomineeProfession: _nomineeProfessionController.text.trim(),

        // Official
        referenceId: _referenceController.text.trim(),
        joiningFee: double.tryParse(_joiningFeeController.text.trim()) ?? 0.0,
        joiningDate: _selectedDate,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Member Registered Successfully!'),
            backgroundColor: darkGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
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
          "Add New Member",
          style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. PROFILE IMAGE UPLOAD
            Center(
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: goldColor, width: 2),
                      color: Colors.white,
                    ),
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _pickedImage != null
                          ? FileImage(_pickedImage!)
                          : null,
                      child: _pickedImage == null
                          ? Icon(
                              Icons.person,
                              size: 50,
                              color: Colors.grey[400],
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: darkGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                "Tap camera to upload photo",
                style: TextStyle(color: Colors.grey[500], fontSize: 12),
              ),
            ),
            const SizedBox(height: 30),

            // 2. PERSONAL INFO
            _buildSectionHeader("Personal Information", Icons.person),
            _buildTextField(
              _nameController,
              "Full Name *",
              Icons.person_outline,
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    _phoneController,
                    "Phone *",
                    Icons.phone_android,
                    type: TextInputType.phone,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildTextField(
                    _nidController,
                    "NID Number *",
                    Icons.badge_outlined,
                    type: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            _buildTextField(
              _addressController,
              "Present Address",
              Icons.location_on_outlined,
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    _professionController,
                    "Profession",
                    Icons.work_outline,
                  ),
                ),
                const SizedBox(width: 15),
                // Blood Group Dropdown
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedBloodGroup,
                        isExpanded: true,
                        icon: Icon(Icons.bloodtype, color: darkGreen),
                        items: _bloodGroups
                            .map(
                              (bg) =>
                                  DropdownMenuItem(value: bg, child: Text(bg)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setState(() => _selectedBloodGroup = val!),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            _buildTextField(
              _emailController,
              "Email (Optional)",
              Icons.email_outlined,
              type: TextInputType.emailAddress,
            ),

            const SizedBox(height: 30),

            // 3. NOMINEE INFO
            _buildSectionHeader("Nominee Information", Icons.family_restroom),
            _buildTextField(
              _nomineeNameController,
              "Nominee Name",
              Icons.person,
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    _nomineeRelationController,
                    "Relation",
                    Icons.people_outline,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildTextField(
                    _nomineeNidController,
                    "Nominee NID",
                    Icons.badge_outlined,
                    type: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            _buildTextField(
              _nomineeProfessionController,
              "Nominee Profession",
              Icons.work_outline,
            ),
            const SizedBox(height: 15),
            _buildTextField(
              _nomineeAddressController,
              "Nominee Address",
              Icons.location_on_outlined,
            ),

            const SizedBox(height: 30),

            // 4. OFFICIAL INFO
            _buildSectionHeader(
              "Official Details",
              Icons.admin_panel_settings_outlined,
            ),
            _buildTextField(
              _referenceController,
              "Reference ID / Name",
              Icons.verified_user_outlined,
            ),
            const SizedBox(height: 15),
            _buildTextField(
              _joiningFeeController,
              "Joining Fee (TK)",
              Icons.monetization_on_outlined,
              type: TextInputType.number,
              hint: "0.00",
            ),
            const SizedBox(height: 15),

            // Date Picker
            GestureDetector(
              onTap: _presentDatePicker,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, color: darkGreen),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Joining Date",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          DateFormat('dd MMMM yyyy').format(_selectedDate),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_drop_down, color: Colors.grey),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),

            // 5. SUBMIT BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkGreen,
                  foregroundColor: Colors.white,
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  shadowColor: darkGreen.withOpacity(0.4),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "REGISTER MEMBER",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- HELPERS ---
  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Icon(icon, color: goldColor, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    TextInputType type = TextInputType.text,
    String? hint,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF0F3D3E), size: 22),
          border: InputBorder.none,
          labelStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
      ),
    );
  }
}
