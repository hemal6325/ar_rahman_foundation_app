import 'package:intl/intl.dart';
import '../models/member_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/profit_provider.dart';

class ProfitScreen extends StatefulWidget {
  const ProfitScreen({super.key});

  @override
  State<ProfitScreen> createState() => _ProfitScreenState();
}

class _ProfitScreenState extends State<ProfitScreen> {
  DateTime _cutoffDate = DateTime.now(); // Default: Today

  @override
  void initState() {
    super.initState();
    // Screen load holei calculate koro
    _recalculate();
  }

  void _recalculate() {
    Future.microtask(() async {
      final profitProvider = Provider.of<ProfitProvider>(
        context,
        listen: false,
      );
      await profitProvider.calculateProfit(cutoffDate: _cutoffDate);
    });
  }

  // Date Picker Function
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _cutoffDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() {
        _cutoffDate = picked;
      });
      // Date change hole abar notun kore hisab koro
      _recalculate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final profitProvider = Provider.of<ProfitProvider>(context);
    final eligibleMembers = profitProvider.eligibleMembers;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profit Distribution"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 1. ELIGIBILITY FILTER CARD
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              color: Colors.white,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.teal,
                  child: Icon(Icons.calendar_month, color: Colors.white),
                ),
                title: const Text(
                  "Eligibility Cutoff Date",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  "Members joined AFTER this date will not get profit.",
                ),
                trailing: Chip(
                  label: Text(DateFormat('dd MMM, yyyy').format(_cutoffDate)),
                  backgroundColor: Colors.teal[50],
                ),
                onTap: _pickDate,
              ),
            ),

            const SizedBox(height: 20),

            // 2. PROFIT AMOUNT CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.teal.shade100),
              ),
              child: Column(
                children: [
                  const Text(
                    "Net Distributable Profit",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 5),

                  if (profitProvider.isLoading)
                    const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(),
                    )
                  else
                    Column(
                      children: [
                        Text(
                          "৳ ${profitProvider.netProfit.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          "${eligibleMembers.length} Members Eligible",
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            if (profitProvider.netProfit > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Projected Share (For ${eligibleMembers.length} Members)",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.teal,
                  ),
                ),
              ),

            const SizedBox(height: 10),

            // 3. MEMBER LIST
            profitProvider.netProfit <= 0
                ? const Padding(
                    padding: EdgeInsets.only(top: 30.0),
                    child: Text(
                      "No profit available or date filter excluded everyone.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: eligibleMembers.length,
                    itemBuilder: (context, index) {
                      MemberModel member = eligibleMembers[index];

                      // Individual Calculation
                      double share = 0;
                      if (profitProvider.totalEligibleMemberDeposit > 0) {
                        share =
                            (member.totalDeposit /
                                profitProvider.totalEligibleMemberDeposit) *
                            profitProvider.netProfit;
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.teal.withOpacity(0.1),
                            child: Text(
                              member.name[0],
                              style: const TextStyle(
                                color: Colors.teal,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            member.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "Joined: ${DateFormat('dd MMM, yy').format(member.joiningDate)} | Deposit: ৳${member.totalDeposit.toStringAsFixed(0)}",
                          ),
                          trailing: Text(
                            "+ ৳ ${share.toStringAsFixed(2)}",
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    },
                  ),

            const SizedBox(height: 30),

            // 4. DISTRIBUTE BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed:
                    (profitProvider.netProfit <= 0 || eligibleMembers.isEmpty)
                    ? null
                    : () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Confirm Distribution"),
                            content: Text(
                              "Are you sure you want to distribute ৳ ${profitProvider.netProfit} to ${eligibleMembers.length} members based on the selected date?",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Cancel"),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  await profitProvider.distributeProfit();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "Profit Distributed Successfully!",
                                        ),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                    // Screen auto refresh hobe karon netProfit 0 hoye jabe
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text("Yes, Distribute"),
                              ),
                            ],
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  foregroundColor: Colors.white,
                  elevation: 3,
                ),
                icon: const Icon(Icons.send_to_mobile),
                label: const Text(
                  "DISTRIBUTE PROFIT NOW",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
