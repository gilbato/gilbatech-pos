import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';

//////////////////////////////////////////////////
// SALES
//////////////////////////////////////////////////

import '../models/sale_model.dart';
import '../services/sales_service.dart';

//////////////////////////////////////////////////
// INVENTORY
//////////////////////////////////////////////////

import '../../inventory/services/inventory_transaction_service.dart';

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

import '../../audit_logs/services/audit_log_service.dart';

class VoidSaleService {

  VoidSaleService._();

//////////////////////////////////////////////////
// UUID
//////////////////////////////////////////////////

  static const Uuid
  _uuid = Uuid();

//////////////////////////////////////////////////
// CACHE
//////////////////////////////////////////////////

  static final Set<String>
  _voidCache = {};

//////////////////////////////////////////////////
// DUPLICATE
//////////////////////////////////////////////////

  static bool isDuplicateVoid(
    String saleId,
  ){

    return _voidCache.contains(
      saleId,
    );

  }

//////////////////////////////////////////////////
// VOID SALE
//////////////////////////////////////////////////

  static Future<bool>
  voidSale({

    required SaleModel sale,

    required String userId,

    required String userName,

    required String userRole,

    required String reason,

    required bool approved,

    required String approvedBy,

  }) async {

//////////////////////////////////////////////////
// VALIDATION
//////////////////////////////////////////////////

    if(
      sale.isVoided
    ){

      throw Exception(
        'Sale already voided',
      );

    }

    if(
      sale.isRefunded
    ){

      throw Exception(
        'Refunded sale cannot be voided',
      );

    }

    if(
      sale.isHeld
    ){

      throw Exception(
        'Held sale cannot be voided',
      );

    }

    if(
      sale.cartItems.isEmpty
    ){

      throw Exception(
        'No items found',
      );

    }

    if(
      reason.trim().isEmpty
    ){

      throw Exception(
        'Reason required',
      );

    }

    if(
      !approved
    ){

      throw Exception(
        'Manager approval required',
      );

    }

    if(
      isDuplicateVoid(
        sale.id,
      )
    ){

      throw Exception(
        'Duplicate void blocked',
      );

    }

    try{

//////////////////////////////////////////////////
// RESTORE STOCK
//////////////////////////////////////////////////

      for(
        final item
        in sale.cartItems
      ){

        await InventoryTransactionService
        .restoreStockFromMap(

          Map<String,dynamic>.from(
            item,
          ),

        );

      }

//////////////////////////////////////////////////
// UPDATE SALE
//////////////////////////////////////////////////

      final updatedSale=

      sale.copyWith(

        isVoided:true,

        updatedAt:
        DateTime.now(),

        voidedAt:
        DateTime.now(),

        transactionStatus:
        'voided',

      );

      await SalesService
      .updateSale(
        updatedSale,
      );

//////////////////////////////////////////////////
// AUDIT
//////////////////////////////////////////////////

      final reference=

      _uuid.v4();

      await AuditLogService
      .logAction(

        userId:
        userId,

        userName:
        userName,

        userRole:
        userRole,

        action:
        'VOID_SALE',

        module:
        'sales',

        description:
        'Receipt ${sale.receiptNumber}',

        severity:
        'warning',

        metadata:{

          'saleId':
          sale.id,

          'reason':
          reason,

          'approvedBy':
          approvedBy,

          'reference':
          reference,

        },

      );

//////////////////////////////////////////////////
// CACHE
//////////////////////////////////////////////////

      _voidCache.add(
        sale.id,
      );

      return true;

    }catch(e){

      debugPrint(
        '[VOID ERROR] $e',
      );

      rethrow;

    }

  }

}