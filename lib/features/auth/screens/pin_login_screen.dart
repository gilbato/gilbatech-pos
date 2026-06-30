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

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/screens/dashboard_screen.dart';

class PinLoginScreen extends StatefulWidget {

  final bool managerMode;

  const PinLoginScreen({
    super.key,
    this.managerMode = false,
  });

  @override
  State<PinLoginScreen> createState() =>
      _PinLoginScreenState();
}

class _PinLoginScreenState
    extends State<PinLoginScreen> {

  //////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////

  String enteredPin = '';

  bool isLoading = false;

  List<UserModel> users = [];

  UserModel? selectedUser;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {

    super.initState();

    loadUsers();
  }

  //////////////////////////////////////////////////
  // LOAD USERS
  //////////////////////////////////////////////////

  Future<void> loadUsers() async {

    try {

      final loadedUsers =
          await AuthService.getUsers();

      if (!mounted) return;

      setState(() {

        users =
            loadedUsers
                .where(
                  (u) => u.isActive,
                )
                .toList();

        if (
            users.isNotEmpty
        ) {

          selectedUser =
              users.first;
        }
      });

    } catch (e) {

      debugPrint(
        'Load User Error: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // LOGIN
  //////////////////////////////////////////////////

  Future<void> login() async {

    if (
        selectedUser == null
    ) {

      showMessage(
        'Select user',
      );

      return;
    }

    setState(() {

      isLoading = true;

    });

    try {

      if (
          enteredPin !=
          selectedUser!.pin
      ) {

        showMessage(
          'Invalid PIN',
        );

        clearPin();

        return;
      }

      await AuthService.saveSession(
        selectedUser!,
      );

      if (!mounted) return;

      if (
          widget.managerMode
      ) {

        Navigator.pop(
          context,
          true,
        );

      } else {

        Navigator.pushReplacement(

          context,

          MaterialPageRoute(

            builder:
                (_) =>
                    const DashboardScreen(),
          ),
        );
      }

    } catch (e) {

      showMessage(
        'Login failed',
      );

    } finally {

      if (mounted) {

        setState(() {

          isLoading = false;

        });
      }
    }
  }

  //////////////////////////////////////////////////
// FINGERPRINT
//////////////////////////////////////////////////

Future<void>
    authenticateFingerprint() async {

  try {

    //////////////////////////////////////////////////
    // CHECK SUPPORT
    //////////////////////////////////////////////////

    final supported =
        await BiometricService
            .isBiometricSupported();

    if (!supported) {

      showMessage(
        'Fingerprint unavailable',
      );

      return;
    }

    //////////////////////////////////////////////////
    // AUTHENTICATE
    //////////////////////////////////////////////////

    final authenticated =
        await BiometricService
            .authenticate();

    if (!authenticated) {

      showMessage(
        'Authentication failed',
      );

      return;
    }

    //////////////////////////////////////////////////
    // USER CHECK
    //////////////////////////////////////////////////

    if (
        selectedUser == null
    ) {

      showMessage(
        'Select user',
      );

      return;
    }

    //////////////////////////////////////////////////
    // SAVE SESSION
    //////////////////////////////////////////////////

    await AuthService.saveSession(
      selectedUser!,
    );

    if (!mounted) return;

    //////////////////////////////////////////////////
    // MANAGER MODE
    //////////////////////////////////////////////////

    if (
        widget.managerMode
    ) {

      Navigator.pop(
        context,
        true,
      );

      return;
    }

    //////////////////////////////////////////////////
    // NORMAL LOGIN
    //////////////////////////////////////////////////

    Navigator.pushReplacement(

      context,

      MaterialPageRoute(

        builder:
            (_) =>
                const DashboardScreen(),
      ),
    );

  } catch (e) {

    debugPrint(
      'Fingerprint Error: $e',
    );

    showMessage(
      'Fingerprint failed',
    );
  }
}
  //////////////////////////////////////////////////
  // PIN METHODS
  //////////////////////////////////////////////////

  Future<void> enterPin(
      String value) async {

    if (
        enteredPin.length >= 4
    ) {
      return;
    }

    setState(() {

      enteredPin += value;

    });

    if (
        enteredPin.length == 4
    ) {

      await login();
    }
  }

  void removePin() {

    if (
        enteredPin.isEmpty
    ) {
      return;
    }

    setState(() {

      enteredPin =
          enteredPin.substring(
        0,
        enteredPin.length - 1,
      );
    });
  }

  void clearPin() {

    setState(() {

      enteredPin = '';

    });
  }

  //////////////////////////////////////////////////
  // USER SWITCHER
  //////////////////////////////////////////////////

  Future<void>
      showUserSwitcher() async {

    await showModalBottomSheet(

      context: context,

      builder: (_) {

        return ListView.builder(

          itemCount:
              users.length,

          itemBuilder:
              (
                context,
                index,
              ) {

            final user =
                users[index];

            return ListTile(

              leading:
                  CircleAvatar(

                child: Text(
                  user.fullName[0],
                ),
              ),

              title:
                  Text(
                user.fullName,
              ),

              subtitle:
                  Text(
                user.role.name,
              ),

              onTap: () {

                setState(() {

                  selectedUser =
                      user;

                  enteredPin =
                      '';
                });

                Navigator.pop(
                  context,
                );
              },
            );
          },
        );
      },
    );
  }

  //////////////////////////////////////////////////
  // MESSAGE
  //////////////////////////////////////////////////

  void showMessage(
      String message) {

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      SnackBar(
        content:
            Text(
          message,
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // KEYPAD BUTTON
  //////////////////////////////////////////////////

  Widget keypadButton(
    String text,
  ) {

    return InkWell(

      onTap: () {

        enterPin(
          text,
        );
      },

      borderRadius:
          BorderRadius.circular(
        15,
      ),

      child: Container(

        width: 75,
        height: 75,

        decoration:
            BoxDecoration(

          color:
              Colors.white,

          borderRadius:
              BorderRadius.circular(
            15,
          ),

          border:
              Border.all(
            color:
                Colors.grey.shade300,
          ),
        ),

        child:
            Center(

          child:
              Text(

            text,

            style:
                const TextStyle(

              fontSize: 22,

              fontWeight:
                  FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // UI
  //////////////////////////////////////////////////

  @override
  Widget build(
      BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(
        0xFFF5F7FA,
      ),

      body: SafeArea(

        child: Center(

          child:
              SingleChildScrollView(

            padding:
                const EdgeInsets.all(
              20,
            ),

            child:
                Container(

              constraints:
                  const BoxConstraints(
                maxWidth: 430,
              ),

              padding:
                  const EdgeInsets.all(
                25,
              ),

              decoration:
                  BoxDecoration(

                color:
                    Colors.white,

                borderRadius:
                    BorderRadius.circular(
                  20,
                ),

                boxShadow: [

                  BoxShadow(

                    color:
                        Colors.black.withValues(alpha:
                      .05,
                    ),

                    blurRadius:
                        10,
                  )
                ],
              ),

              child:
                  Column(

                children: [

                  CircleAvatar(

                    radius: 45,

                    backgroundColor:
                        AppColors.primary,

                    child:
                        Text(

                      selectedUser
                              ?.fullName[0] ??
                          '?',

                      style:
                          const TextStyle(

                        color:
                            Colors.white,

                        fontSize:
                            28,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 15,
                  ),

                  Text(

                    selectedUser
                            ?.fullName ??
                        '',

                    style:
                        const TextStyle(

                      fontSize: 22,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  TextButton.icon(

                    onPressed:
                        showUserSwitcher,

                    icon:
                        const Icon(
                      Icons.people,
                    ),

                    label:
                        const Text(
                      'Switch User',
                    ),
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  Row(

                    mainAxisAlignment:
                        MainAxisAlignment.center,

                    children:
                        List.generate(
                      4,
                      (index) {

                        return Container(

                          width: 16,
                          height: 16,

                          margin:
                              const EdgeInsets.all(
                            6,
                          ),

                          decoration:
                              BoxDecoration(

                            shape:
                                BoxShape.circle,

                            color:
                                index <
                                        enteredPin.length
                                    ? AppColors.primary
                                    : Colors.grey.shade300,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  Wrap(

                    spacing: 15,
                    runSpacing: 15,

                    children: [

                      for (
                        int i = 1;
                        i <= 9;
                        i++
                      )

                        keypadButton(
                          '$i',
                        ),

                      InkWell(

                        onTap:
                            authenticateFingerprint,

                        child:
                            const SizedBox(

                          width: 75,
                          height: 75,

                          child:
                              Icon(
                            Icons.fingerprint,
                            size: 35,
                            color:
                                Colors.green,
                          ),
                        ),
                      ),

                      keypadButton(
                        '0',
                      ),

                      InkWell(

                        onTap:
                            removePin,

                        child:
                            const SizedBox(

                          width: 75,
                          height: 75,

                          child:
                              Icon(
                            Icons.backspace,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  if (isLoading)

                    const CircularProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}