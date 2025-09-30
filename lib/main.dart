import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_chat_app/providers/app_provider.dart';
import 'package:ai_chat_app/screens/main_screen.dart';
import 'package:ai_chat_app/screens/login_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AppProvider(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Chat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'ProductSans',
        scaffoldBackgroundColor: Color(0xFFfafcff),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: AuthWrapper(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/main': (context) => MainScreen(),
      },
    );
  }
}

/// Wrapper widget to handle authentication state
class AuthWrapper extends StatefulWidget {
  @override
  _AuthWrapperState createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Initialize the app provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      appProvider.initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, _) {
        // Show loading indicator while initializing
        if (appProvider.isLoading && appProvider.authData == null) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF5d6cf7)),
              ),
            ),
          );
        }

        // Show login screen if not authenticated
        if (appProvider.authData == null) {
          return LoginScreen();
        }

        // Show main screen if authenticated
        return MainScreen();
      },
    );
  }
}
