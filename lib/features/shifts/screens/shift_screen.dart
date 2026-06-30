import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../auth/models/user_model.dart';
import '../../dashboard/models/dashboard_summary_model.dart';
import '../models/shift_model.dart';
import '../services/shift_service.dart';

class ShiftScreen extends StatefulWidget {
  final UserModel currentUser;
  final DashboardSummaryModel dashboardSummary;

  const ShiftScreen({
    super.key,
    required this.currentUser,
    required this.dashboardSummary,
  });

  @override
  State<ShiftScreen> createState() => _ShiftScreenState();
}

class _ShiftScreenState extends State<ShiftScreen> {
  final openingController = TextEditingController();
  final closingController = TextEditingController();

  ShiftModel? currentShift;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadShift();
  }

  @override
  void dispose() {
    openingController.dispose();
    closingController.dispose();
    super.dispose();
  }

  Future<void> loadShift() async {
    setState(() => loading = true);

    currentShift = await ShiftService.getOpenShift(
      widget.currentUser.id,
    );

    if (mounted) {
      setState(() => loading = false);
    }
  }

  String money(double value) {
    return NumberFormat('#,##0.00').format(value);
  }

  Future<void> openShift() async {
    try {
      final amount = double.tryParse(
            openingController.text.trim(),
          ) ??
          0;

      await ShiftService.openShift(
        user: widget.currentUser,
        openingCash: amount,
      );

      await loadShift();
    } catch (e) {
      showMessage(e.toString());
    }
  }

  Future<void> closeShift() async {
    try {
      final amount = double.tryParse(
            closingController.text.trim(),
          ) ??
          0;

      await ShiftService.closeShift(
        user: widget.currentUser,
        dashboard: widget.dashboardSummary,
        actualCash: amount,
      );

      await loadShift();
    } catch (e) {
      showMessage(e.toString());
    }
  }

  void showMessage(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
      ),
    );
  }

  Widget infoCard(
    String title,
    String value,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shift Management'),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Padding(
              padding: const EdgeInsets.all(20),
              child: currentShift == null
                  ? Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Open New Shift',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),

                        TextField(
                          controller: openingController,
                          keyboardType:
                              TextInputType.number,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Opening Cash',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: openShift,
                            child: const Text(
                              'OPEN SHIFT',
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Shift Active',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 20),

                        infoCard(
                          'Cashier',
                          currentShift!.userName,
                        ),

                        infoCard(
                          'Opened',
                          DateFormat(
                            'dd MMM yyyy hh:mm a',
                          ).format(
                            currentShift!.openedAt,
                          ),
                        ),

                        infoCard(
                          'Opening Cash',
                          money(
                            currentShift!
                                .openingCash,
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextField(
                          controller:
                              closingController,
                          keyboardType:
                              TextInputType.number,
                          decoration:
                              const InputDecoration(
                            labelText:
                                'Actual Closing Cash',
                            border:
                                OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed:
                                closeShift,
                            child: const Text(
                              'CLOSE SHIFT',
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
    );
  }
}