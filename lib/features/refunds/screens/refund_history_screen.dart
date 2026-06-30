import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/refund_model.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../services/refund_service.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import '../widgets/refund_card.dart';

class RefundsScreen
    extends StatefulWidget {
  const RefundsScreen({
    super.key,
  });

  @override
  State<RefundsScreen>
      createState() =>
          _RefundsScreenState();
}

class _RefundsScreenState
    extends State<RefundsScreen> {
  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  List<RefundModel>
      refunds = [];

  List<RefundModel>
      filteredRefunds = [];

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool isLoading = true;

  bool isRefreshing = false;

  //////////////////////////////////////////////////
  // SEARCH
  //////////////////////////////////////////////////

  final TextEditingController
      searchController =
      TextEditingController();

  //////////////////////////////////////////////////
  // FILTER
  //////////////////////////////////////////////////

  String selectedFilter =
      'ALL';

  //////////////////////////////////////////////////
  // FILTERS
  //////////////////////////////////////////////////

  final List<String>
      filters = [
    'ALL',
    'COMPLETED',
    'PENDING',
    'FAILED',
    'RECOVERY',
  ];

  //////////////////////////////////////////////////
  // ANALYTICS
  //////////////////////////////////////////////////

  double totalRefundAmount =
      0;

  int totalRefunds = 0;

  int pendingRefunds = 0;

  int failedRefunds = 0;

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadRefunds();
  }

  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  @override
  void dispose() {
    searchController.dispose();

    super.dispose();
  }

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void>
      loadRefunds() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
        });
      }

      //////////////////////////////////////////////////
      // LOAD REFUNDS
      //////////////////////////////////////////////////

      final loadedRefunds =
          await RefundService
              .getRefunds();

      //////////////////////////////////////////////////
      // SORT
      //////////////////////////////////////////////////

      loadedRefunds.sort(
        (
          a,
          b,
        ) {
          return b.createdAt
              .compareTo(
            a.createdAt,
          );
        },
      );

      //////////////////////////////////////////////////
      // ANALYTICS
      //////////////////////////////////////////////////

      double amount = 0;

      int pending = 0;

      int failed = 0;

      for (final refund
          in loadedRefunds) {
        amount +=
            refund.refundAmount;

        final status =
            refund.status.name
                .toLowerCase();

        if (status ==
            'pending') {
          pending++;
        }

        if (status ==
            'failed') {
          failed++;
        }
      }

      if (!mounted) {
        return;
      }

      setState(() {
        refunds =
            loadedRefunds;

        filteredRefunds =
            loadedRefunds;

        totalRefundAmount =
            amount;

        totalRefunds =
            loadedRefunds.length;

        pendingRefunds =
            pending;

        failedRefunds =
            failed;

        isLoading = false;
      });

      applyFilters();
    } catch (e) {
      debugPrint(
        '[REFUNDS LOAD ERROR] $e',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });
    }
  }

  //////////////////////////////////////////////////
  // REFRESH
  //////////////////////////////////////////////////

  Future<void> refresh() async {
    if (isRefreshing) {
      return;
    }

    try {
      setState(() {
        isRefreshing = true;
      });

      await loadRefunds();
    } finally {
      if (mounted) {
        setState(() {
          isRefreshing =
              false;
        });
      }
    }
  }

  //////////////////////////////////////////////////
  // FILTERS
  //////////////////////////////////////////////////

  void applyFilters() {
    List<RefundModel>
        results = [
      ...refunds,
    ];

    //////////////////////////////////////////////////
    // STATUS
    //////////////////////////////////////////////////

    if (selectedFilter !=
        'ALL') {
      results = results.where(
        (
          refund,
        ) {
          final status =
              refund.status.name
                  .toLowerCase();

          //////////////////////////////////////////////////
          // RECOVERY
          //////////////////////////////////////////////////

          if (selectedFilter ==
              'RECOVERY') {
            return refund
                .recoveryRequired;
          }

          return status ==
              selectedFilter
                  .toLowerCase();
        },
      ).toList();
    }

    //////////////////////////////////////////////////
    // SEARCH
    //////////////////////////////////////////////////

    final search =
        searchController.text
            .trim()
            .toLowerCase();

    if (search.isNotEmpty) {
      results = results.where(
        (
          refund,
        ) {
          return refund
                  .refundNumber
                  .toLowerCase()
                  .contains(
                    search,
                  ) ||
              refund
                  .receiptNumber
                  .toLowerCase()
                  .contains(
                    search,
                  ) ||
              refund
                  .cashierName
                  .toLowerCase()
                  .contains(
                    search,
                  ) ||
              refund
                  .customerName
                  .toLowerCase()
                  .contains(
                    search,
                  );
        },
      ).toList();
    }

    //////////////////////////////////////////////////
    // SORT
    //////////////////////////////////////////////////

    results.sort(
      (
        a,
        b,
      ) {
        return b.createdAt
            .compareTo(
          a.createdAt,
        );
      },
    );

    //////////////////////////////////////////////////
    // UPDATE
    //////////////////////////////////////////////////

    setState(() {
      filteredRefunds =
          results;
    });
  }

  //////////////////////////////////////////////////
  // MONEY
  //////////////////////////////////////////////////

  String formatMoney(
    double value,
  ) {
    try {
      return NumberFormat(
        '#,##0.00',
      ).format(
        value,
      );
    } catch (_) {
      return '0.00';
    }
  }

  //////////////////////////////////////////////////
  // SUMMARY CARD
  //////////////////////////////////////////////////

  Widget buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 145,

        padding:
            const EdgeInsets.all(
          18,
        ),

        decoration: BoxDecoration(
          color:
              Colors.white,

          borderRadius:
              BorderRadius.circular(
            24,
          ),

          border: Border.all(
            color:
                DashboardConstants
                    .borderColor,
          ),

          boxShadow:
              DashboardConstants
                  .cardShadow,
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,

          children: [
            //////////////////////////////////////////////////
            // ICON
            //////////////////////////////////////////////////

            Container(
              width: 52,

              height: 52,

              decoration:
                  BoxDecoration(
                color:
                    color
                        .withValues(alpha:
                  0.10,
                ),

                borderRadius:
                    BorderRadius.circular(
                  18,
                ),
              ),

              child: Icon(
                icon,

                color: color,
              ),
            ),

            const Spacer(),

            //////////////////////////////////////////////////
            // VALUE
            //////////////////////////////////////////////////

            FittedBox(
              fit:
                  BoxFit.scaleDown,

              alignment:
                  Alignment.centerLeft,

              child: Text(
                value,

                maxLines: 1,

                style:
                    TextStyle(
                  fontSize: 20,

                  fontWeight:
                      FontWeight.w800,

                  color: color,
                ),
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            //////////////////////////////////////////////////
            // TITLE
            //////////////////////////////////////////////////

            Text(
              title,

              style: TextStyle(
                fontSize: 13,

                fontWeight:
                    FontWeight.w600,

                color: Colors
                    .grey
                    .shade700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // FILTER CHIP
  //////////////////////////////////////////////////

  Widget buildFilterChip(
    String label,
  ) {
    final bool selected =
        selectedFilter ==
            label;

    return Padding(
      padding:
          const EdgeInsets.only(
        right: 10,
      ),

      child: ChoiceChip(
        label: Text(
          label,
        ),

        selected:
            selected,

        onSelected: (_) {
          setState(() {
            selectedFilter =
                label;
          });

          applyFilters();
        },

        selectedColor:
            AppColors.primary,

        backgroundColor:
            Colors.white,

        labelStyle: TextStyle(
          fontWeight:
              FontWeight.w700,

          color:
              selected
                  ? Colors.white
                  : DashboardConstants
                      .secondaryColor,
        ),

        shape:
            RoundedRectangleBorder(
          borderRadius:
              BorderRadius.circular(
            16,
          ),

          side: BorderSide(
            color:
                selected
                    ? AppColors
                        .primary
                    : DashboardConstants
                        .borderColor,
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // HEADER
  //////////////////////////////////////////////////

  Widget buildHeader() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(
        24,
      ),

      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin:
              Alignment.topLeft,

          end:
              Alignment.bottomRight,

          colors: [
            DashboardConstants
                .refundColor,

            const Color(
              0xFF991B1B,
            ),
          ],
        ),

        borderRadius:
            BorderRadius.circular(
          30,
        ),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black
                    .withValues(alpha:
              0.08,
            ),

            blurRadius: 18,

            offset:
                const Offset(
              0,
              8,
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
          // TITLE
          //////////////////////////////////////////////////

          const Text(
            'Refund Governance Center',

            style: TextStyle(
              fontSize: 26,

              fontWeight:
                  FontWeight.w800,

              color: Colors.white,
            ),
          ),

          const SizedBox(
            height: 10,
          ),

          //////////////////////////////////////////////////
          // DESCRIPTION
          //////////////////////////////////////////////////

          Text(
            'Institutional monitoring of refunds, inventory restoration and financial recovery events.',

            style: TextStyle(
              fontSize: 13,

              height: 1.5,

              color: Colors.white
                  .withValues(alpha:
                0.82,
              ),
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // SEARCH
  //////////////////////////////////////////////////

  Widget buildSearchBar() {
    return TextField(
      controller:
          searchController,

      onChanged: (_) {
        applyFilters();
      },

      decoration:
          InputDecoration(
        hintText:
            'Search refund number, receipt or cashier...',

        prefixIcon:
            const Icon(
          Icons.search_rounded,
        ),

        filled: true,

        fillColor:
            Colors.white,

        contentPadding:
            const EdgeInsets.symmetric(
          vertical: 16,
        ),

        border:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            20,
          ),

          borderSide:
              BorderSide(
            color:
                DashboardConstants
                    .borderColor,
          ),
        ),

        enabledBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            20,
          ),

          borderSide:
              BorderSide(
            color:
                DashboardConstants
                    .borderColor,
          ),
        ),

        focusedBorder:
            OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(
            20,
          ),

          borderSide:
              BorderSide(
            color:
                AppColors.primary,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // EMPTY
  //////////////////////////////////////////////////

  Widget buildEmptyState() {
    return Padding(
      padding:
          const EdgeInsets.only(
        top: 80,
      ),

      child: Column(
        children: [
          Container(
            width: 110,

            height: 110,

            decoration:
                BoxDecoration(
              color:
                  Colors.white,

              borderRadius:
                  BorderRadius.circular(
                30,
              ),
            ),

            child: Icon(
              Icons.undo_rounded,

              size: 52,

              color: Colors
                  .grey
                  .shade400,
            ),
          ),

          const SizedBox(
            height: 24,
          ),

          const Text(
            'No Refund Records',

            style: TextStyle(
              fontSize: 20,

              fontWeight:
                  FontWeight.w700,

              color:
                  Color(
                0xFF111827,
              ),
            ),
          ),

          const SizedBox(
            height: 10,
          ),

          Text(
            'Refund governance records will appear here.',

            style: TextStyle(
              fontSize: 13,

              color: Colors
                  .grey
                  .shade600,
            ),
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
          DashboardConstants
              .backgroundColor,

      //////////////////////////////////////////////////
      // APP BAR
      //////////////////////////////////////////////////

      appBar: AppBar(
        elevation: 0,

        backgroundColor:
            Colors.white,

        foregroundColor:
            DashboardConstants
                .secondaryColor,

        title: const Text(
          'Refund Governance',

          style: TextStyle(
            fontWeight:
                FontWeight.w700,
          ),
        ),

        actions: [
          IconButton(
            tooltip:
                'Refresh',

            onPressed:
                refresh,

            icon: const Icon(
              Icons.refresh_rounded,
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
              : RefreshIndicator(
                  onRefresh:
                      refresh,

                  child:
                      SingleChildScrollView(
                    physics:
                        const BouncingScrollPhysics(),

                    padding:
                        const EdgeInsets.all(
                      18,
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [
                        //////////////////////////////////////////////////
                        // HEADER
                        //////////////////////////////////////////////////

                        buildHeader(),

                        const SizedBox(
                          height: 24,
                        ),

                        //////////////////////////////////////////////////
                        // SEARCH
                        //////////////////////////////////////////////////

                        buildSearchBar(),

                        const SizedBox(
                          height: 24,
                        ),

                        //////////////////////////////////////////////////
                        // ANALYTICS
                        //////////////////////////////////////////////////

                        Row(
                          children: [
                            buildSummaryCard(
                              title:
                                  'Refund Amount',

                              value:
                                  'TSh ${formatMoney(totalRefundAmount)}',

                              icon:
                                  Icons.undo_rounded,

                              color:
                                  DashboardConstants
                                      .refundColor,
                            ),

                            const SizedBox(
                              width: 14,
                            ),

                            buildSummaryCard(
                              title:
                                  'Total Refunds',

                              value:
                                  totalRefunds
                                      .toString(),

                              icon:
                                  Icons.receipt_long_rounded,

                              color:
                                  DashboardConstants
                                      .warningColor,
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 14,
                        ),

                        Row(
                          children: [
                            buildSummaryCard(
                              title:
                                  'Pending',

                              value:
                                  pendingRefunds
                                      .toString(),

                              icon:
                                  Icons.pending_actions_rounded,

                              color:
                                  DashboardConstants
                                      .creditColor,
                            ),

                            const SizedBox(
                              width: 14,
                            ),

                            buildSummaryCard(
                              title:
                                  'Failed',

                              value:
                                  failedRefunds
                                      .toString(),

                              icon:
                                  Icons.error_outline_rounded,

                              color:
                                  DashboardConstants
                                      .dangerColor,
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 28,
                        ),

                        //////////////////////////////////////////////////
                        // FILTERS
                        //////////////////////////////////////////////////

                        SizedBox(
                          height: 52,

                          child: ListView.builder(
                            scrollDirection:
                                Axis.horizontal,

                            itemCount:
                                filters.length,

                            itemBuilder:
                                (
                                  context,
                                  index,
                                ) {
                              return buildFilterChip(
                                filters[
                                    index],
                              );
                            },
                          ),
                        ),

                        const SizedBox(
                          height: 28,
                        ),

                        //////////////////////////////////////////////////
                        // REFUNDS
                        //////////////////////////////////////////////////

                        if (filteredRefunds
                            .isEmpty)
                          buildEmptyState()
                        else
                          ListView.builder(
                            shrinkWrap: true,

                            physics:
                                const NeverScrollableScrollPhysics(),

                            itemCount:
                                filteredRefunds
                                    .length,

                            itemBuilder:
                                (
                                  context,
                                  index,
                                ) {
                              final refund =
                                  filteredRefunds[
                                      index];

                              return RefundCard(
                                refund:
                                    refund,
                              );
                            },
                          ),

                        const SizedBox(
                          height: 40,
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}