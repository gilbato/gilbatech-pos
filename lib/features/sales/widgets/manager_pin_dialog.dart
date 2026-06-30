import 'package:flutter/material.dart';
import '../../auth/services/auth_service.dart';

class ManagerPinDialog extends StatefulWidget {
  final String permission;

  const ManagerPinDialog({
    super.key,
    this.permission = '',
  });

  static Future<bool> show(
    BuildContext context, {
    String permission = '',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ManagerPinDialog(
        permission: permission,
      ),
    );

    return result ?? false;
  }

  @override
  State<ManagerPinDialog> createState() =>
      _ManagerPinDialogState();
}

class _ManagerPinDialogState
    extends State<ManagerPinDialog> {
  final TextEditingController pinController =
      TextEditingController();

  final FocusNode pinFocus =
      FocusNode();

  bool loading = false;

  bool obscurePin = true;

  String error = '';

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (mounted) {
        pinFocus.requestFocus();
      }
    });
  }

  //////////////////////////////////////////////////
  // VERIFY MANAGER PIN
  //////////////////////////////////////////////////

  Future<void> verify() async {
    if (loading) return;

    final enteredPin =
        pinController.text.trim();

    if (enteredPin.isEmpty) {
      setState(() {
        error = 'Manager PIN required';
      });

      return;
    }

    setState(() {
      loading = true;
      error = '';
    });

    try {
      //////////////////////////////////////////////////
      // VALIDATE DIRECTLY FROM SETTINGS
      //////////////////////////////////////////////////

      final isValid =
          await AuthService
              .validateManagerPin(
        enteredPin,
      );

      debugPrint(
        'Entered PIN: "$enteredPin"',
      );

      debugPrint(
        'Validation Result: $isValid',
      );

      if (isValid) {
        debugPrint(
          'Manager PIN approved',
        );

        if (!mounted) return;

        Navigator.pop(
          context,
          true,
        );

        return;
      }

      if (mounted) {
        setState(() {
          error =
              'Invalid manager PIN';
        });
      }
    } catch (e) {
      debugPrint(
        '[MANAGER PIN ERROR] $e',
      );

      if (mounted) {
        setState(() {
          error =
              'Failed to verify PIN';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    pinController.dispose();
    pinFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return AlertDialog(
      shape:
          RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(
          20,
        ),
      ),

      title: const Text(
        'Manager Approval',
      ),

      content: Column(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          if (widget.permission
              .isNotEmpty)
            Padding(
              padding:
                  const EdgeInsets
                      .only(
                bottom: 12,
              ),
              child: Text(
                widget.permission,
                textAlign:
                    TextAlign.center,
              ),
            ),

          TextField(
            controller:
                pinController,
            focusNode: pinFocus,
            obscureText:
                obscurePin,
            keyboardType:
                TextInputType.number,
            textInputAction:
                TextInputAction.done,

            decoration:
                InputDecoration(
              labelText:
                  'Manager PIN',

              errorText:
                  error.isEmpty
                      ? null
                      : error,

              prefixIcon:
                  const Icon(
                Icons.lock,
              ),

              suffixIcon:
                  IconButton(
                icon: Icon(
                  obscurePin
                      ? Icons
                          .visibility
                      : Icons
                          .visibility_off,
                ),
                onPressed: () {
                  setState(() {
                    obscurePin =
                        !obscurePin;
                  });
                },
              ),
            ),

            onSubmitted:
                (_) => verify(),
          ),
        ],
      ),

      actions: [
        TextButton(
          onPressed:
              loading
                  ? null
                  : () {
                      Navigator.pop(
                        context,
                        false,
                      );
                    },
          child: const Text(
            'Cancel',
          ),
        ),

        ElevatedButton(
          onPressed:
              loading
                  ? null
                  : verify,

          child: loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child:
                      CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Text(
                  'Approve',
                ),
        ),
      ],
    );
  }
}