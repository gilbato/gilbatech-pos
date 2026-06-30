import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';

class ExecutiveKpiGrid
    extends StatelessWidget {
  final double sales;
  final double profit;
  final int orders;
  final int customers;

  const ExecutiveKpiGrid({
    super.key,
    required this.sales,
    required this.profit,
    required this.orders,
    required this.customers,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return GridView.count(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.45,
      children: [
        _currencyCard(
          title: 'Sales',
          amount: sales,
          icon: Icons.payments,
          iconColor: Colors.blue,
        ),

        _currencyCard(
          title: 'Profit',
          amount: profit,
          icon: Icons.trending_up,
          iconColor: Colors.green,
        ),

        _valueCard(
          title: 'Orders',
          value: orders.toString(),
          icon: Icons.receipt_long,
          iconColor: Colors.orange,
        ),

        _valueCard(
          title: 'Customers',
          value:
              customers.toString(),
          icon: Icons.people,
          iconColor: Colors.purple,
        ),
      ],
    );
  }

  Widget _currencyCard({
    required String title,
    required double amount,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(
        16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration:
                BoxDecoration(
              color: iconColor
                  .withValues(
                alpha: 0.15,
              ),
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
            ),
            child: Icon(
              icon,
              color: iconColor,
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment
                      .center,
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  title,
                  style:
                      const TextStyle(
                    fontSize: 12,
                    color:
                        Colors.grey,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                FutureBuilder<
                    String>(
                  future:
                      CurrencyHelper
                          .money(
                    amount,
                  ),
                  builder: (
                    context,
                    snapshot,
                  ) {
                    return FittedBox(
                      fit: BoxFit
                          .scaleDown,
                      alignment:
                          Alignment
                              .centerLeft,
                      child: Text(
                        snapshot.data ??
                            '0.00',
                        style:
                            const TextStyle(
                          fontSize:
                              18,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _valueCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      padding:
          const EdgeInsets.all(
        16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration:
                BoxDecoration(
              color: iconColor
                  .withValues(
                alpha: 0.15,
              ),
              borderRadius:
                  BorderRadius.circular(
                12,
              ),
            ),
            child: Icon(
              icon,
              color: iconColor,
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment
                      .center,
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  title,
                  style:
                      const TextStyle(
                    fontSize: 12,
                    color:
                        Colors.grey,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                Text(
                  value,
                  style:
                      const TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight
                            .bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}