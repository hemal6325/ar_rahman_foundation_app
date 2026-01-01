import 'package:intl/intl.dart';
import '../models/member_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/member_provider.dart';

class ResignedMembersScreen extends StatefulWidget {
  const ResignedMembersScreen({super.key});

  @override
  State<ResignedMembersScreen> createState() => _ResignedMembersScreenState();
}

class _ResignedMembersScreenState extends State<ResignedMembersScreen> {
  List<MemberModel> _inactiveMembers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final list = await Provider.of<MemberProvider>(
      context,
      listen: false,
    ).fetchInactiveMembers();
    setState(() {
      _inactiveMembers = list;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Resigned / Inactive Members"),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _inactiveMembers.isEmpty
          ? const Center(child: Text("No resigned members found."))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _inactiveMembers.length,
              itemBuilder: (context, index) {
                final member = _inactiveMembers[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.grey.shade300,
                      child: const Icon(Icons.person_off, color: Colors.grey),
                    ),
                    title: Text(
                      member.name,
                      style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: Colors.grey,
                      ),
                    ),
                    subtitle: Text(
                      "Joined: ${DateFormat('dd MMM yyyy').format(member.joiningDate)}",
                    ),
                    trailing: ElevatedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Re-activate Member?"),
                            content: const Text(
                              "They will be treated as a NEW member.\n\nJoining Date will be updated to TODAY.",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Cancel"),
                              ),
                              ElevatedButton(
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  await Provider.of<MemberProvider>(
                                    context,
                                    listen: false,
                                  ).reactivateMember(member.id);
                                  _loadData(); // Refresh list
                                  if (mounted)
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "Member Re-activated Successfully!",
                                        ),
                                      ),
                                    );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text("Confirm Re-join"),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text("Re-join"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
