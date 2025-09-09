import 'package:flutter/material.dart';
import 'package:wittywallet/auth/auth_gate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imhwcmt3dGd5aGpvZHpva2V3b3JpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY3MjE0NjUsImV4cCI6MjA3MjI5NzQ2NX0.J9634qVK8dFRFPFIxvibieaParMTDG18j86aLBVSP2o',
    url: 'https://hprkwtgyhjodzokewori.supabase.co',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(),
      theme: ThemeData(primarySwatch: Colors.yellow),
    );
  }
}
