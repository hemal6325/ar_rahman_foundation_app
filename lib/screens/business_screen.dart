import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import '../models/business_model.dart';
import 'package:provider/provider.dart';
import '../providers/business_provider.dart';
import '../providers/transaction_provider.dart';

class BusinessScreen extends StatefulWidget {
  const BusinessScreen({super.key});

  @override
  State<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends State<BusinessScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Form Controllers
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _profitAmountController = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    Future.microtask(
      () => Provider.of<BusinessProvider>(
        context,
        listen: false,
      ).fetchBusinesses(),
    );
  }

  // Date Picker
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Business & Investment"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: "Active Projects"),
            Tab(text: "New Investment"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildProjectList(), _buildNewInvestmentForm()],
      ),
    );
  }

  // --- TAB 1: ACTIVE PROJECTS ---
  // --- TAB 1: ALL PROJECTS (Active & Closed) ---
  // --- TAB 1: ALL PROJECTS (Active & Closed) ---
  Widget _buildProjectList() {
    final businessProvider = Provider.of<BusinessProvider>(context);
    final transProvider = Provider.of<TransactionProvider>(
      context,
      listen: false,
    );

    if (businessProvider.businesses.isEmpty) {
      return const Center(child: Text("No business records found."));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: businessProvider.businesses.length,
      itemBuilder: (context, index) {
        BusinessModel biz = businessProvider.businesses[index];

        Color cardColor = biz.isActive ? Colors.white : Colors.grey.shade200;
        Color statusColor = biz.isActive ? Colors.green : Colors.grey;
        String statusText = biz.isActive ? "Running" : "Closed";

        return Card(
          color: cardColor,
          elevation: biz.isActive ? 3 : 1,
          margin: const EdgeInsets.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        biz.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: biz.isActive ? Colors.blueGrey : Colors.grey,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: statusColor),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),
                Row(
                  children: [
                    Chip(
                      label: Text(
                        "Invested: ৳ ${biz.investedAmount.toStringAsFixed(0)}",
                      ),
                      backgroundColor: Colors.orange[50],
                    ),
                    const SizedBox(width: 10),
                    Chip(
                      label: Text(
                        "Profit Given: ৳ ${biz.totalProfitGiven.toStringAsFixed(0)}",
                      ),
                      backgroundColor: Colors.green[50],
                    ),
                  ],
                ),

                const SizedBox(height: 5),
                Text(
                  "Start Date: ${DateFormat('dd MMM, yyyy').format(biz.startDate)}",
                  style: const TextStyle(color: Colors.grey),
                ),

                // Actions
                if (biz.isActive) ...[
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _showAddProfitDialog(biz),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text("Add Profit"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),

                      // CLOSE PROJECT BUTTON (Updated Logic)
                      TextButton.icon(
                        onPressed: () {
                          // Controller for Return Amount (Default = Invested Amount)
                          TextEditingController returnAmountController =
                              TextEditingController(
                                text: biz.investedAmount.toString(),
                              );

                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text("Close Project?"),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Closing '${biz.name}' will stop this project.",
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    "How much Capital is returning?",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    "(Edit this if there is a Loss)",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  TextField(
                                    controller: returnAmountController,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      border: OutlineInputBorder(),
                                      suffixText: "BDT",
                                      labelText: "Returned Amount",
                                    ),
                                  ),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text("Cancel"),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    double returnAmt =
                                        double.tryParse(
                                          returnAmountController.text,
                                        ) ??
                                        0;
                                    Navigator.pop(ctx);
                                    await businessProvider.closeProject(
                                      business: biz,
                                      returnAmount:
                                          returnAmt, // User input amount jabe
                                      transProvider: transProvider,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text("Confirm Close"),
                                ),
                              ],
                            ),
                          );
                        },
                        icon: const Icon(Icons.close, color: Colors.red),
                        label: const Text(
                          "Close Project",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // --- DIALOG: ADD PROFIT ---
  void _showAddProfitDialog(BusinessModel biz) {
    _profitAmountController.clear();
    DateTime profitDate = DateTime.now();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text("Add Profit for ${biz.name}"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _profitAmountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Profit Amount",
                    suffixText: "BDT",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                ListTile(
                  title: Text(
                    "Date: ${DateFormat('dd MMM, yyyy').format(profitDate)}",
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: profitDate,
                      firstDate: DateTime(2023),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null)
                      setDialogState(() => profitDate = picked);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (_profitAmountController.text.isNotEmpty) {
                    await Provider.of<BusinessProvider>(
                      context,
                      listen: false,
                    ).addProfitReturn(
                      businessId: biz.id,
                      businessName: biz.name,
                      amount: double.parse(_profitAmountController.text),
                      date: profitDate,
                      transProvider: Provider.of<TransactionProvider>(
                        context,
                        listen: false,
                      ),
                    );
                    if (mounted) Navigator.pop(ctx);
                  }
                },
                child: const Text("Save Profit"),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- TAB 2: NEW INVESTMENT FORM ---
  Widget _buildNewInvestmentForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: "Project / Business Name",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.business),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Investment Amount",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.money),
              suffixText: "BDT",
            ),
          ),
          const SizedBox(height: 15),
          ListTile(
            tileColor: Colors.grey[200],
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            title: Text(
              "Investment Date: ${DateFormat('dd MMM, yyyy').format(_selectedDate)}",
            ),
            trailing: const Icon(Icons.calendar_month, color: Colors.blueGrey),
            onTap: _pickDate,
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                if (_nameController.text.isNotEmpty &&
                    _amountController.text.isNotEmpty) {
                  await Provider.of<BusinessProvider>(
                    context,
                    listen: false,
                  ).startNewInvestment(
                    name: _nameController.text,
                    amount: double.parse(_amountController.text),
                    date: _selectedDate,
                    transProvider: Provider.of<TransactionProvider>(
                      context,
                      listen: false,
                    ),
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Investment Started Successfully!"),
                    ),
                  );
                  _nameController.clear();
                  _amountController.clear();
                  _tabController.animateTo(0); // Go to list
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                foregroundColor: Colors.white,
              ),
              child: const Text("START INVESTMENT"),
            ),
          ),
        ],
      ),
    );
  }
}
