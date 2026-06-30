import '../models/credit_alert_model.dart';
import '../models/sale_model.dart';

import 'credit_customer_service.dart';
import 'customer_blacklist_service.dart';
import 'sales_box_service.dart';

class CreditAlertService {

  final CreditCustomerService
      _creditService =
      CreditCustomerService();

  final CustomerBlacklistService
      _blacklistService =
      CustomerBlacklistService();

  //////////////////////////////////////////////////
  // ALL ALERTS
  //////////////////////////////////////////////////

  Future<List<CreditAlertModel>>
      getAlerts()
  async {

    final alerts =
        <CreditAlertModel>[];

    final box =
        await SalesBoxService.openBox();

    final sales =
        box.values
            .map(
              (data) => SaleModel.fromMap(
                Map<String,
                    dynamic>.from(
                  data,
                ),
              ),
            )
            .where(
              (sale) =>
                  !sale.isVoided,
            )
            .toList();

    final processed =
        <String>{};

    for (final sale in sales) {

      final phone =
          sale.customerPhone;

      if (processed.contains(
        phone,
      )) {
        continue;
      }

      processed.add(phone);

      //////////////////////////////////////////////////
      // SUMMARY
      //////////////////////////////////////////////////

      final summary =
          await _creditService
              .getSummary(
        phone,
      );

      //////////////////////////////////////////////////
      // BLACKLIST
      //////////////////////////////////////////////////

      final blacklisted =
          await _blacklistService
              .isBlacklisted(
        phone,
      );

      if (blacklisted) {

        alerts.add(
          CreditAlertModel(

            customerName:
                sale.customerName,

            customerPhone:
                phone,

            alertType:
                'BLACKLIST',

            message:
                'Customer is blacklisted.',

            createdAt:
                DateTime.now(),
          ),
        );
      }

      //////////////////////////////////////////////////
      // OVERDUE
      //////////////////////////////////////////////////

      if (summary.overdueLoans >
          0) {

        alerts.add(
          CreditAlertModel(

            customerName:
                sale.customerName,

            customerPhone:
                phone,

            alertType:
                'OVERDUE',

            message:
                '${summary.overdueLoans} overdue loan(s).',

            createdAt:
                DateTime.now(),
          ),
        );
      }

      //////////////////////////////////////////////////
      // HIGH RISK
      //////////////////////////////////////////////////

      if (summary.riskLevel ==
          'HIGH') {

        alerts.add(
          CreditAlertModel(

            customerName:
                sale.customerName,

            customerPhone:
                phone,

            alertType:
                'HIGH_RISK',

            message:
                'Customer classified as HIGH RISK.',

            createdAt:
                DateTime.now(),
          ),
        );
      }

      //////////////////////////////////////////////////
      // HIGH DEBT
      //////////////////////////////////////////////////

      if (summary
              .outstandingBalance >
          5000000) {

        alerts.add(
          CreditAlertModel(

            customerName:
                sale.customerName,

            customerPhone:
                phone,

            alertType:
                'HIGH_DEBT',

            message:
                'Outstanding debt exceeds threshold.',

            createdAt:
                DateTime.now(),
          ),
        );
      }
    }

    return alerts;
  }
}