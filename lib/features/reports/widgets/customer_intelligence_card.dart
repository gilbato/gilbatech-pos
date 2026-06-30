import 'package:flutter/material.dart';

import '../../../shared/utils/currency_helper.dart';
import '../models/customer_intelligence_model.dart';

class CustomerIntelligenceCard
    extends StatelessWidget {
  final CustomerIntelligenceModel data;

  const CustomerIntelligenceCard({
    super.key,
    required this.data,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(
          20,
        ),
      ),
      child: Padding(
        padding:
            const EdgeInsets.all(
          20,
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            const Text(
              'Customer Intelligence',
              style: TextStyle(
                fontSize: 22,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              'Customer behavior, debt and collections',
              style: TextStyle(
                color:
                    Colors.grey.shade600,
              ),
            ),

            const SizedBox(
              height: 24,
            ),

            _buildRow(
              'Top Customer',
              data.topCustomer,
            ),

            _buildCurrencyRow(
              'Top Customer Spend',
              data.topCustomerSpend,
            ),

            _buildRow(
              'Highest Debtor',
              data.highestDebtor,
            ),

            _buildCurrencyRow(
              'Outstanding Debt',
              data.highestDebt,
            ),

            _buildRow(
              'Total Customers',
              data.totalCustomers
                  .toString(),
            ),

            _buildCurrencyRow(
              'Average Spend',
              data.averageSpend,
            ),

            _buildRow(
              'Collection Rate',
              '${data.collectionRate.toStringAsFixed(1)}%',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(
    String title,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style:
                  const TextStyle(
                fontSize: 16,
              ),
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign:
                  TextAlign.end,
              maxLines: 2,
              overflow:
                  TextOverflow.ellipsis,
              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyRow(
    String title,
    double value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style:
                  const TextStyle(
                fontSize: 16,
              ),
            ),
          ),

          const SizedBox(
            width: 12,
          ),

          Expanded(
            flex: 3,
            child:
                FutureBuilder<String>(
              future:
                  CurrencyHelper.money(
                value,
              ),
              builder: (
                context,
                snapshot,
              ) {
                return Text(
                  snapshot.data ??
                      '0.00',
                  textAlign:
                      TextAlign.end,
                  maxLines: 2,
                  overflow:
                      TextOverflow.ellipsis,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 16,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}