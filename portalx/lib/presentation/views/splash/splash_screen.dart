import 'package:flutter/material.dart';
import 'package:portalx/presentation/view_models/auth_viewmodel.dart';
import 'package:portalx/routes/app_routes.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() async {
    await Future.delayed(const Duration(seconds: 2));
    
    final viewModel = Provider.of<AuthViewModel>(context, listen: false);
    
    // Check if user is already logged in
    if (viewModel.currentUser != null) {
      // User is logged in, go to dashboard
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } else {
      // Check if biometric login is available and enabled
      await viewModel.checkBiometricAvailability();
      
      if (viewModel.biometricAvailable) {
        // Try biometric login
        final success = await viewModel.loginWithBiometric();
        
        if (success) {
          Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
          return;
        }
      }
      
      // Go to login screen
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            Image.asset(
              'assets/images/logo.png',
              height: 150,
              width: 150,
            ),
            const SizedBox(height: 20),
            const Text(
              'PortalX',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Student Portal',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 30),
            const CircularProgressIndicator(
              color: Colors.blue,
            ),
          ],
        ),
      ),
    );
  }
}