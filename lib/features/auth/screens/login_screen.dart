import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/services/biometric_service.dart';
import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// AUTH
//////////////////////////////////////////////////

import '../models/user_model.dart';
import '../services/auth_service.dart';
import 'pin_login_screen.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/screens/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {

  const LoginScreen({
    super.key,
  });

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  //////////////////////////////////////////////////
  // CONTROLLERS
  //////////////////////////////////////////////////

  final TextEditingController
      usernameController =
          TextEditingController();

  final TextEditingController
      passwordController =
          TextEditingController();

  //////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////

  bool obscurePassword = true;

  bool isLoading = false;

  bool biometricLoading = false;

  //////////////////////////////////////////////////
  // LOGIN
  //////////////////////////////////////////////////

  Future<void> login() async {

    FocusScope.of(
      context,
    ).unfocus();

    final username =
        usernameController.text
            .trim();

    final password =
        passwordController.text
            .trim();

    if (
        username.isEmpty ||
        password.isEmpty
    ) {

      showMessage(
        'Please fill all fields',
      );

      return;
    }

    setState(() {

      isLoading = true;

    });

    try {

      final UserModel? user =
          await AuthService.login(

        username:
            username,

        password:
            password,
      );

      if (
          user == null
      ) {

        showMessage(
          'Invalid credentials',
        );

        return;
      }

      if (
          !user.isActive
      ) {

        showMessage(
          'Account disabled',
        );

        return;
      }

      await AuthService.saveSession(
        user,
      );

      if (
          !mounted
      ) {
        return;
      }

      Navigator.pushAndRemoveUntil(

        context,

        MaterialPageRoute(

          builder:
              (_) =>
                  const DashboardScreen(),
        ),

        (
          route,
        ) =>
            false,
      );

    } catch (e) {

      debugPrint(
        'Login Error: $e',
      );

      showMessage(
        'Login failed',
      );

    } finally {

      if (
          mounted
      ) {

        setState(() {

          isLoading = false;

        });
      }
    }
  }

  //////////////////////////////////////////////////
  // FINGERPRINT LOGIN
  //////////////////////////////////////////////////

  Future<void>
      loginWithFingerprint() async {

    setState(() {

      biometricLoading =
          true;
    });

    try {

      final supported =
          await BiometricService
              .isBiometricSupported();

      if (
          !supported
      ) {

        showMessage(
          'Fingerprint unavailable',
        );

        return;
      }

      final authenticated =
          await BiometricService
              .authenticate();

      if (
          !authenticated
      ) {

        showMessage(
          'Authentication failed',
        );

        return;
      }

      final users =
          await AuthService
              .getUsers();

      UserModel? user;

      try {

        user =
            users.firstWhere(

          (
            u,
          ) =>
              u.fingerprintEnabled &&
              u.isActive,
        );

      } catch (_) {

        user =
            null;
      }

      if (
          user ==
          null
      ) {

        showMessage(
          'No fingerprint user found',
        );

        return;
      }

      await AuthService.saveSession(
        user,
      );

      if (
          !mounted
      ) {
        return;
      }

      Navigator.pushAndRemoveUntil(

        context,

        MaterialPageRoute(

          builder:
              (_) =>
                  const DashboardScreen(),
        ),

        (
          route,
        ) =>
            false,
      );

    } catch (e) {

      debugPrint(
        e.toString(),
      );

      showMessage(
        'Fingerprint login failed',
      );

    } finally {

      if (
          mounted
      ) {

        setState(() {

          biometricLoading =
              false;
        });
      }
    }
  }

  //////////////////////////////////////////////////
  // PIN LOGIN
  //////////////////////////////////////////////////

  void openPinLogin() {

    Navigator.push(

      context,

      MaterialPageRoute(

        builder:
            (_) =>
                const PinLoginScreen(),
      ),
    );
  }

  //////////////////////////////////////////////////
  // MESSAGE
  //////////////////////////////////////////////////

  void showMessage(
    String message,
  ) {

    if (
        !mounted
    ) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      SnackBar(

        behavior:
            SnackBarBehavior.floating,

        content:
            Text(
          message,
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  @override
  void dispose() {

    usernameController.dispose();

    passwordController.dispose();

    super.dispose();
  }

  //////////////////////////////////////////////////
  // UI
  //////////////////////////////////////////////////

  
@override
Widget build(BuildContext context) {
  return Scaffold(
    backgroundColor: const Color(0xFFF5F7FA),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 430,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  //////////////////////////////////////////////////
                  // HEADER
                  //////////////////////////////////////////////////

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(30),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.storefront,
                            size: 45,
                            color: AppColors.primary,
                          ),
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'Gilbatech POS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          'Enterprise Point Of Sale System',
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),

                  //////////////////////////////////////////////////
                  // FORM
                  //////////////////////////////////////////////////

                  Padding(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      children: [
                        TextField(
                          controller: usernameController,
                          decoration: InputDecoration(
                            labelText: 'Username',
                            prefixIcon: const Icon(
                              Icons.person_outline,
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextField(
                          controller: passwordController,
                          obscureText: obscurePassword,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  obscurePassword =
                                      !obscurePassword;
                                });
                              },
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed:
                                isLoading ? null : login,
                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor:
                                  AppColors.primary,
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'LOGIN',
                                  ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        Wrap(
                          alignment:
                              WrapAlignment.center,
                          spacing: 20,
                          runSpacing: 10,
                          children: [
                            IconButton(
                              onPressed:
                                  biometricLoading
                                      ? null
                                      : loginWithFingerprint,
                              icon: const Icon(
                                Icons.fingerprint,
                                size: 40,
                                color: Colors.green,
                              ),
                            ),

                            OutlinedButton.icon(
                              onPressed:
                                  openPinLogin,
                              icon: const Icon(
                                Icons.pin,
                              ),
                              label: const Text(
                                'PIN Login',
                              ),
                              style:
                                  OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

  }
