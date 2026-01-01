import '../screens/login_screen.dart';
import 'package:flutter/material.dart';
import '../screens/member_list_screen.dart';
import '../screens/all_transactions_screen.dart';
import '../screens/resigned_members_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: Colors.green),
            accountName: Text("Admin / Cashier"),
            accountEmail: Text("ar.rahman.foundation@gmail.com"),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: Colors.green),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text("Dashboard"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text("Members List"),
            onTap: () {
              // Navigate to Members
              Navigator.pop(context); // Drawer close
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MembersListScreen()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.archive, color: Colors.blueGrey),
            title: const Text("Resigned Members (Archive)"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ResignedMembersScreen(),
                ),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.receipt_long, color: Colors.blueGrey),
            title: const Text("All Transactions (Ledger)"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AllTransactionsScreen(),
                ),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout", style: TextStyle(color: Colors.red)),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
