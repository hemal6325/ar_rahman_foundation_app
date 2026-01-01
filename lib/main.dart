import 'screens/login_screen.dart';
import 'providers/loan_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/member_provider.dart';
import 'providers/profit_provider.dart';
import 'providers/business_provider.dart';
import 'providers/transaction_provider.dart';
import 'package:firebase_core/firebase_core.dart';

// Screens

// Providers

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Web-er jonno Manual Configuration
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDPbfwTLczXGB_sLG95TJ39_76mYcFwNC4",
        appId: "1:346718667738:web:d9e03f29775633bda7f6e3",
        messagingSenderId: "346718667738",
        projectId: "ar-rahman-foundation",
        storageBucket: "ar-rahman-foundation.firebasestorage.app",
        authDomain: "ar-rahman-foundation.firebaseapp.com",
      ),
    );
  } catch (e) {
    print("Firebase Init Error: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MemberProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(
          create: (_) => LoanProvider(),
        ), // Eita thaka must
        ChangeNotifierProvider(create: (_) => ProfitProvider()),
        ChangeNotifierProvider(create: (_) => BusinessProvider()),
      ],
      child: MaterialApp(
        title: 'AR Rahman Foundation',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.green,
          scaffoldBackgroundColor: Colors.green[50],
          useMaterial3: true,
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
