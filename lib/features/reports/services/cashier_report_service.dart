import '../../sales/models/sale_model.dart';
import '../../sales/services/sales_transaction_service.dart';

class CashierReportService {

  //////////////////////////////////////////////////
  // GENERATE REPORT
  //////////////////////////////////////////////////

  static Future<Map<String, dynamic>>
  generateReport(
    String cashierId,
  ) async {

    //////////////////////////////////////////////////
    // LOAD SALES
    //////////////////////////////////////////////////

    final List<SaleModel> sales =

    await SalesTransactionService
        .getTransactions();

    //////////////////////////////////////////////////
    // FILTER CASHIER SALES
    //////////////////////////////////////////////////

    final List<SaleModel>
    cashierSales =

    sales.where(

      (sale) =>

      sale.cashierId
      ==
      cashierId,

    ).toList();

    //////////////////////////////////////////////////
    // VARIABLES
    //////////////////////////////////////////////////

    double revenue = 0;

    double profit = 0;

    int transactions = 0;

    int productsSold = 0;

    //////////////////////////////////////////////////
    // PROCESS
    //////////////////////////////////////////////////

    for(
      final sale
      in cashierSales
    ){

      revenue +=
      sale.total;

      profit +=
      sale.profit;

      productsSold +=
      sale.totalItems;

      transactions++;

    }

    //////////////////////////////////////////////////
    // RETURN
    //////////////////////////////////////////////////

    return {

      'transactions':
      transactions,

      'revenue':
      revenue,

      'profit':
      profit,

      'productsSold':
      productsSold,

    };

  }

}