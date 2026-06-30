
import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/pending_transaction_model.dart';

//////////////////////////////////////////////////
// ENUMS
//////////////////////////////////////////////////

import '../enums/transaction_state.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../services/transaction_recovery_service.dart';

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

import '../../audit_logs/services/audit_log_service.dart';

class FailedTransactionsScreen
    extends StatefulWidget {
  const FailedTransactionsScreen({
    super.key,
  });

  @override
  State<FailedTransactionsScreen>
      createState() =>
          _FailedTransactionsScreenState();
}

class _FailedTransactionsScreenState
    extends State<
        FailedTransactionsScreen> {
  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool isLoading = true;

  bool isRefreshing =
      false;

  bool isReplaying =
      false;

  bool hasError = false;

  String errorMessage =
      '';

  String searchQuery =
      '';

  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  List<PendingTransactionModel>
      transactions = [];

  //////////////////////////////////////////////////
  // SAFE SET STATE
  //////////////////////////////////////////////////

  void safeSetState(
    VoidCallback callback,
  ) {
    if (!mounted) {
      return;
    }

    setState(callback);
  }

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadTransactions();
  }

  //////////////////////////////////////////////////
  // LOAD TRANSACTIONS
  //////////////////////////////////////////////////

  Future<void>
      loadTransactions({
    bool forceRefresh =
        false,
  }) async {
    //////////////////////////////////////////////////
    // DUPLICATE PROTECTION
    //////////////////////////////////////////////////

    if (isRefreshing) {
      return;
    }

    try {
      //////////////////////////////////////////////////
      // STATE
      //////////////////////////////////////////////////

      isRefreshing = true;

      safeSetState(() {
        isLoading = true;

        hasError = false;

        errorMessage = '';
      });

      //////////////////////////////////////////////////
      // LOAD
      //////////////////////////////////////////////////

      final failed =
          await TransactionRecoveryService
              .getFailedTransactions();

      //////////////////////////////////////////////////
      // SORT
      //////////////////////////////////////////////////

      failed.sort((
        a,
        b,
      ) {
        return b.createdAt
            .compareTo(
          a.createdAt,
        );
      });

      //////////////////////////////////////////////////
      // UPDATE UI
      //////////////////////////////////////////////////

      safeSetState(() {
        transactions =
            failed;

        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        'FAILED TRANSACTION LOAD ERROR -> $e',
      );

      safeSetState(() {
        hasError = true;

        errorMessage =
            e.toString();

        isLoading = false;
      });
    } finally {
      isRefreshing = false;
    }
  }

  //////////////////////////////////////////////////
  // FILTERED TRANSACTIONS
  //////////////////////////////////////////////////

  List<PendingTransactionModel>
      get filteredTransactions {
    if (searchQuery
        .trim()
        .isEmpty) {
      return transactions;
    }

    final query =
        searchQuery
            .toLowerCase()
            .trim();

    return transactions.where((
      transaction,
    ) {
      return transaction.id
              .toLowerCase()
              .contains(
                query,
              ) ||
          transaction
              .transactionType
              .toLowerCase()
              .contains(
                query,
              ) ||
          transaction
              .state
              .name
              .toLowerCase()
              .contains(
                query,
              ) ||
          transaction.lastError
              .toLowerCase()
              .contains(
                query,
              );
    }).toList();
  }

  //////////////////////////////////////////////////
  // FORMAT DATE
  //////////////////////////////////////////////////

  String formatDate(
    DateTime date,
  ) {
    try {
      return DateFormat(
        'dd MMM yyyy • hh:mm a',
      ).format(
        date,
      );
    } catch (_) {
      return 'Unknown';
    }
  }

  //////////////////////////////////////////////////
// STATUS COLOR
//////////////////////////////////////////////////

Color getStatusColor(
  TransactionState state,
) {
  switch (state) {
    //////////////////////////////////////////////////
    // COMPLETED
    //////////////////////////////////////////////////

    case TransactionState
          .completed:
      return Colors.green;

    //////////////////////////////////////////////////
    // FAILED
    //////////////////////////////////////////////////

    case TransactionState
          .failed:
      return Colors.red;

    //////////////////////////////////////////////////
    // PROCESSING
    //////////////////////////////////////////////////

    case TransactionState
          .processing:
      return Colors.orange;

    //////////////////////////////////////////////////
    // PREPARING
    //////////////////////////////////////////////////

    case TransactionState
          .preparing:
      return Colors.blue;

    //////////////////////////////////////////////////
    // RECOVERY PENDING
    //////////////////////////////////////////////////

    case TransactionState
          .recoveryPending:
      return Colors.deepOrange;

    //////////////////////////////////////////////////
    // PENDING
    //////////////////////////////////////////////////

    case TransactionState
          .pending:
      return Colors.deepPurple;

    //////////////////////////////////////////////////
    // FUTURE SAFE
    //////////////////////////////////////////////////

    default:
      return Colors.blueGrey;
  }
}
  //////////////////////////////////////////////////
  // REPLAY TRANSACTION
  //////////////////////////////////////////////////

  Future<void>
      replayTransaction(
    PendingTransactionModel
        transaction,
  ) async {
    //////////////////////////////////////////////////
    // DUPLICATE PROTECTION
    //////////////////////////////////////////////////

    if (isReplaying) {
      return;
    }

    try {
      //////////////////////////////////////////////////
      // STATE
      //////////////////////////////////////////////////

      safeSetState(() {
        isReplaying = true;
      });

      //////////////////////////////////////////////////
      // AUDIT
      //////////////////////////////////////////////////

      try {
        await AuditLogService
            .logSystemEvent(
          action:
              'RECOVERY_REPLAY_STARTED',

          description:
              transaction.id,

          metadata: {
            'transactionId':
                transaction.id,

            'transactionType':
                transaction
                    .transactionType,
          },
        );
      } catch (_) {}

      //////////////////////////////////////////////////
      // RECOVER
      //////////////////////////////////////////////////

      await TransactionRecoveryService
          .recoverTransaction(
        transaction,
      );

      //////////////////////////////////////////////////
      // AUDIT
      //////////////////////////////////////////////////

      try {
        await AuditLogService
            .logSystemEvent(
          action:
              'RECOVERY_REPLAY_COMPLETED',

          description:
              transaction.id,

          metadata: {
            'transactionId':
                transaction.id,
          },
        );
      } catch (_) {}

      //////////////////////////////////////////////////
      // REFRESH
      //////////////////////////////////////////////////

      await loadTransactions(
        forceRefresh: true,
      );

      //////////////////////////////////////////////////
      // MESSAGE
      //////////////////////////////////////////////////

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Recovery replay completed.',
          ),
        ),
      );
    } catch (e) {
      debugPrint(
        'RECOVERY REPLAY ERROR -> $e',
      );

      //////////////////////////////////////////////////
      // AUDIT
      //////////////////////////////////////////////////

      try {
        await AuditLogService
            .logSystemEvent(
          action:
              'RECOVERY_REPLAY_FAILED',

          description:
              e.toString(),

          metadata: {
            'transactionId':
                transaction.id,
          },
        );
      } catch (_) {}

      //////////////////////////////////////////////////
      // MESSAGE
      //////////////////////////////////////////////////

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          backgroundColor:
              Colors.red,

          content: Text(
            'Replay failed: $e',
          ),
        ),
      );
    } finally {
      //////////////////////////////////////////////////
      // RELEASE
      //////////////////////////////////////////////////

      safeSetState(() {
        isReplaying = false;
      });
    }
  }

  //////////////////////////////////////////////////
  // MARK RESOLVED
  //////////////////////////////////////////////////

  Future<void>
      markResolved(
    PendingTransactionModel
        transaction,
  ) async {
    try {
      //////////////////////////////////////////////////
      // DELETE RECOVERY ENTRY
      //////////////////////////////////////////////////

      await TransactionRecoveryService
          .deleteTransaction(
        transaction.id,
      );

      //////////////////////////////////////////////////
      // AUDIT
      //////////////////////////////////////////////////

      try {
        await AuditLogService
            .logSystemEvent(
          action:
              'RECOVERY_MARKED_RESOLVED',

          description:
              transaction.id,

          metadata: {
            'transactionId':
                transaction.id,
          },
        );
      } catch (_) {}

      //////////////////////////////////////////////////
      // REFRESH
      //////////////////////////////////////////////////

      await loadTransactions(
        forceRefresh: true,
      );

      //////////////////////////////////////////////////
      // MESSAGE
      //////////////////////////////////////////////////

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'Recovery transaction resolved.',
          ),
        ),
      );
    } catch (e) {
      debugPrint(
        'MARK RESOLVED ERROR -> $e',
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          backgroundColor:
              Colors.red,

          content: Text(
            'Resolve failed: $e',
          ),
        ),
      );
    }
  }

  //////////////////////////////////////////////////
  // ERROR VIEW
  //////////////////////////////////////////////////

  Widget buildErrorView() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(
          24,
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment
                  .center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.red,
            ),

            const SizedBox(
              height: 20,
            ),

            const Text(
              'Recovery Center Failed To Load',
              style: TextStyle(
                fontSize: 16,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Text(
              errorMessage,
              textAlign:
                  TextAlign.center,
            ),

            const SizedBox(
              height: 24,
            ),

            ElevatedButton(
              onPressed: () {
                loadTransactions(
                  forceRefresh:
                      true,
                );
              },
              child: const Text(
                'Retry',
              ),
            ),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // EMPTY VIEW
  //////////////////////////////////////////////////

  Widget buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment
                .center,
        children: const [
          Icon(
            Icons.verified,
            size: 90,
            color: Colors.green,
          ),

          SizedBox(
            height: 20,
          ),

          Text(
            'No Failed Transactions',
            style: TextStyle(
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          SizedBox(
            height: 10,
          ),

          Text(
            'Commercial recovery system is healthy.',
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // TRANSACTION CARD
  //////////////////////////////////////////////////

  Widget buildTransactionCard(
    PendingTransactionModel
        transaction,
  ) {
    final statusColor =
        getStatusColor(
      transaction.state,
    );

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),

      padding:
          const EdgeInsets.all(
        18,
      ),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(
          24,
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withValues(alpha:
              0.05,
            ),

            blurRadius: 12,

            offset:
                const Offset(
              0,
              6,
            ),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment
                .start,

        children: [
          //////////////////////////////////////////////////
          // HEADER
          //////////////////////////////////////////////////

          Row(
            children: [
              Expanded(
                child: Text(
                  transaction
                      .transactionType,

                  style:
                      const TextStyle(
                    fontSize: 18,

                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal:
                      12,
                  vertical: 6,
                ),

                decoration:
                    BoxDecoration(
                  color: statusColor
                      .withValues(alpha:
                    0.15,
                  ),

                  borderRadius:
                      BorderRadius.circular(
                    30,
                  ),
                ),

                child: Text(
                  transaction
                      .state
                      .name,

                  style: TextStyle(
                    color:
                        statusColor,

                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 14,
          ),

          //////////////////////////////////////////////////
          // ID
          //////////////////////////////////////////////////

          SelectableText(
            transaction.id,

            style:
                const TextStyle(
              fontSize: 13,

              color:
                  Colors.black54,
            ),
          ),

          const SizedBox(
            height: 14,
          ),

          //////////////////////////////////////////////////
          // REFERENCE
          //////////////////////////////////////////////////

          Text(
            'Reference: ${transaction.referenceId}',

            style:
                const TextStyle(
              fontWeight:
                  FontWeight.w600,
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          //////////////////////////////////////////////////
          // DATE
          //////////////////////////////////////////////////

          Row(
            children: [
              const Icon(
                Icons.access_time,

                size: 18,

                color:
                    Colors.grey,
              ),

              const SizedBox(
                width: 8,
              ),

              Text(
                formatDate(
                  transaction
                      .createdAt,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 14,
          ),

          //////////////////////////////////////////////////
          // RETRY COUNT
          //////////////////////////////////////////////////

          Text(
            'Retry Count: ${transaction.retryCount}',
          ),

          const SizedBox(
            height: 14,
          ),

          //////////////////////////////////////////////////
          // ERROR
          //////////////////////////////////////////////////

          if (transaction
              .lastError
              .trim()
              .isNotEmpty)
            Container(
              width:
                  double.infinity,

              padding:
                  const EdgeInsets.all(
                14,
              ),

              decoration:
                  BoxDecoration(
                color: Colors.red
                    .withValues(alpha:
                  0.08,
                ),

                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
              ),

              child: Text(
                transaction
                    .lastError,

                style:
                    const TextStyle(
                  color:
                      Colors.red,
                ),
              ),
            ),

          const SizedBox(
            height: 18,
          ),

          //////////////////////////////////////////////////
          // ACTIONS
          //////////////////////////////////////////////////

          Row(
            children: [
              //////////////////////////////////////////////////
              // REPLAY
              //////////////////////////////////////////////////

              Expanded(
                child:
                    ElevatedButton.icon(
                  onPressed:
                      isReplaying
                          ? null
                          : () {
                              replayTransaction(
                                transaction,
                              );
                            },

                  icon: const Icon(
                    Icons.refresh,
                  ),

                  label: const Text(
                    'Replay',
                  ),

                  style:
                      ElevatedButton.styleFrom(
                    backgroundColor:
                        AppColors
                            .primary,

                    foregroundColor:
                        Colors.white,

                    padding:
                        const EdgeInsets.symmetric(
                      vertical:
                          14,
                    ),

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(
                width: 12,
              ),

              //////////////////////////////////////////////////
              // RESOLVE
              //////////////////////////////////////////////////

              Expanded(
                child:
                    OutlinedButton.icon(
                  onPressed: () {
                    markResolved(
                      transaction,
                    );
                  },

                  icon: const Icon(
                    Icons.check_circle,
                  ),

                  label: const Text(
                    'Resolve',
                  ),

                  style:
                      OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(
                      vertical:
                          14,
                    ),

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          const Color(
        0xFFF5F7FB,
      ),

      //////////////////////////////////////////////////
      // APP BAR
      //////////////////////////////////////////////////

      appBar: AppBar(
        elevation: 0,

        centerTitle: true,

        backgroundColor:
            AppColors.primary,

        title: const Text(
          'Recovery Center',
        ),

        actions: [
          IconButton(
            onPressed:
                isLoading
                    ? null
                    : () {
                        loadTransactions(
                          forceRefresh:
                              true,
                        );
                      },

            icon: const Icon(
              Icons.refresh,
            ),
          ),
        ],
      ),

      //////////////////////////////////////////////////
      // BODY
      //////////////////////////////////////////////////

      body:
          isLoading
              ? const Center(
                  child:
                      CircularProgressIndicator(),
                )
              : hasError
                  ? buildErrorView()
                  : Column(
                      children: [
                        //////////////////////////////////////////////////
                        // HEADER
                        //////////////////////////////////////////////////

                        Container(
                          width:
                              double.infinity,

                          padding:
                              const EdgeInsets.all(
                            20,
                          ),

                          decoration:
                              const BoxDecoration(
                            color:
                                AppColors.primary,
                          ),

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [
                              Text(
                                '${filteredTransactions.length} Failed Transactions',

                                style:
                                    const TextStyle(
                                  color:
                                      Colors.white,

                                  fontSize:
                                      22,

                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),

                              const SizedBox(
                                height: 8,
                              ),

                              const Text(
                                'Commercial recovery durability center',

                                style:
                                    TextStyle(
                                  color:
                                      Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),

                        //////////////////////////////////////////////////
                        // SEARCH
                        //////////////////////////////////////////////////

                        Padding(
                          padding:
                              const EdgeInsets.all(
                            16,
                          ),

                          child:
                              TextField(
                            onChanged: (
                              value,
                            ) {
                              safeSetState(() {
                                searchQuery =
                                    value;
                              });
                            },

                            decoration:
                                InputDecoration(
                              hintText:
                                  'Search recovery transactions...',

                              prefixIcon:
                                  const Icon(
                                Icons.search,
                              ),

                              filled:
                                  true,

                              fillColor:
                                  Colors.white,

                              border:
                                  OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                  18,
                                ),

                                borderSide:
                                    BorderSide.none,
                              ),
                            ),
                          ),
                        ),

                        //////////////////////////////////////////////////
                        // EMPTY
                        //////////////////////////////////////////////////

                        if (filteredTransactions
                            .isEmpty)
                          Expanded(
                            child:
                                buildEmptyView(),
                          )

                        //////////////////////////////////////////////////
                        // LIST
                        //////////////////////////////////////////////////

                        else
                          Expanded(
                            child:
                                RefreshIndicator(
                              onRefresh:
                                  () {
                                return loadTransactions(
                                  forceRefresh:
                                      true,
                                );
                              },

                              child:
                                  ListView.builder(
                                physics:
                                    const BouncingScrollPhysics(),

                                padding:
                                    const EdgeInsets.only(
                                  left:
                                      16,
                                  right:
                                      16,
                                  bottom:
                                      30,
                                ),

                                itemCount:
                                    filteredTransactions
                                        .length,

                                itemBuilder: (
                                  context,
                                  index,
                                ) {
                                  final transaction =
                                      filteredTransactions[
                                          index];

                                  return buildTransactionCard(
                                    transaction,
                                  );
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
    );
  }
}