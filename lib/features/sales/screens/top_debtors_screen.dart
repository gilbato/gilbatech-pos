import 'package:flutter/material.dart';

import '../services/top_debtors_service.dart';

class TopDebtorsScreen
    extends StatefulWidget {

  const TopDebtorsScreen({
    super.key,
  });

  @override
  State<TopDebtorsScreen>
      createState() =>
          _TopDebtorsScreenState();
}

class _TopDebtorsScreenState
    extends State<
        TopDebtorsScreen> {

  //////////////////////////////////////////////////
  // SERVICE
  //////////////////////////////////////////////////

  final TopDebtorsService
      _service =
      TopDebtorsService();

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  List<DebtorModel>
      debtors = [];

  bool loading = true;

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void> loadData()
  async {

    try {

      final result =
          await _service
              .getTopDebtors();

      if (!mounted) {
        return;
      }

      setState(() {
        debtors = result;
      });

    } finally {

      if (mounted) {

        setState(() {
          loading = false;
        });
      }
    }
  }

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();
    loadData();
  }

  //////////////////////////////////////////////////
  // UI
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'Top Debtors',
        ),
      ),

      body: loading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : debtors.isEmpty

              ? const Center(
                  child: Text(
                    'No debtors found',
                  ),
                )

              : RefreshIndicator(

                  onRefresh:
                      loadData,

                  child: ListView.builder(

                    padding:
                        const EdgeInsets.all(
                      16,
                    ),

                    itemCount:
                        debtors.length,

                    itemBuilder:
                        (
                      context,
                      index,
                    ) {

                      final debtor =
                          debtors[index];

                      return Card(

                        margin:
                            const EdgeInsets.only(
                          bottom: 12,
                        ),

                        child: ListTile(

                          leading:
                              CircleAvatar(
                            child: Text(
                              '${index + 1}',
                            ),
                          ),

                          title: Text(
                            debtor
                                .customerName,
                          ),

                          subtitle:
                              Column(

                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [

                              Text(
                                debtor
                                    .customerPhone,
                              ),

                              Text(
                                'Active Loans: '
                                '${debtor.activeLoans}',
                              ),

                              Text(
                                'Overdue Loans: '
                                '${debtor.overdueLoans}',
                              ),
                            ],
                          ),

                          trailing:
                              Column(

                            mainAxisAlignment:
                                MainAxisAlignment
                                    .center,

                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .end,

                            children: [

                              const Text(
                                'Debt',
                              ),

                              Text(
                                debtor
                                    .outstandingBalance
                                    .toStringAsFixed(
                                      2,
                                    ),
                                style:
                                    const TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}