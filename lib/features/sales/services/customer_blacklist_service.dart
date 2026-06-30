import '../models/customer_blacklist_model.dart';

import 'customer_blacklist_box_service.dart';

class CustomerBlacklistService {

  //////////////////////////////////////////////////
  // ADD TO BLACKLIST
  //////////////////////////////////////////////////

  Future<void> blacklistCustomer({

    required String customerPhone,

    required String customerName,

    required String reason,

    required String createdBy,

    bool permanent = false,

    DateTime? blockedUntil,

  }) async {

    final box =
        await CustomerBlacklistBoxService
            .openBox();

    final blacklist =
        CustomerBlacklistModel(

      customerPhone:
          customerPhone.trim(),

      customerName:
          customerName.trim(),

      reason:
          reason.trim(),

      permanent:
          permanent,

      blockedUntil:
          blockedUntil,

      createdBy:
          createdBy,

      createdAt:
          DateTime.now(),
    );

    await box.put(
      customerPhone.trim(),
      blacklist.toMap(),
    );
  }

  //////////////////////////////////////////////////
  // REMOVE BLACKLIST
  //////////////////////////////////////////////////

  Future<void>
      removeBlacklist(
    String customerPhone,
  ) async {

    final box =
        await CustomerBlacklistBoxService
            .openBox();

    await box.delete(
      customerPhone.trim(),
    );
  }

  //////////////////////////////////////////////////
  // GET BLACKLIST RECORD
  //////////////////////////////////////////////////

  Future<CustomerBlacklistModel?>
      getBlacklistRecord(
    String customerPhone,
  ) async {

    final box =
        await CustomerBlacklistBoxService
            .openBox();

    final data =
        box.get(
      customerPhone.trim(),
    );

    if (data == null) {
      return null;
    }

    return CustomerBlacklistModel
        .fromMap(
      Map<dynamic, dynamic>.from(
        data,
      ),
    );
  }

  //////////////////////////////////////////////////
  // IS BLACKLISTED
  //////////////////////////////////////////////////

  Future<bool>
      isBlacklisted(
    String customerPhone,
  ) async {

    final record =
        await getBlacklistRecord(
      customerPhone,
    );

    if (record == null) {
      return false;
    }

    return record.isActive;
  }

  //////////////////////////////////////////////////
  // BLACKLIST REASON
  //////////////////////////////////////////////////

  Future<String?>
      getBlacklistReason(
    String customerPhone,
  ) async {

    final record =
        await getBlacklistRecord(
      customerPhone,
    );

    return record?.reason;
  }

  //////////////////////////////////////////////////
  // ALL ACTIVE BLACKLISTS
  //////////////////////////////////////////////////

  Future<List<
      CustomerBlacklistModel>>
      getActiveBlacklists()
  async {

    final box =
        await CustomerBlacklistBoxService
            .openBox();

    return box.values

        .map(
          (data) =>
              CustomerBlacklistModel
                  .fromMap(
            Map<dynamic,
                dynamic>.from(
              data,
            ),
          ),
        )

        .where(
          (record) =>
              record.isActive,
        )

        .toList();
  }

  //////////////////////////////////////////////////
  // PERMANENT BLACKLISTS
  //////////////////////////////////////////////////

  Future<List<
      CustomerBlacklistModel>>
      getPermanentBlacklists()
  async {

    final active =
        await getActiveBlacklists();

    return active
        .where(
          (record) =>
              record.permanent,
        )
        .toList();
  }

  //////////////////////////////////////////////////
  // TEMPORARY BLACKLISTS
  //////////////////////////////////////////////////

  Future<List<
      CustomerBlacklistModel>>
      getTemporaryBlacklists()
  async {

    final active =
        await getActiveBlacklists();

    return active
        .where(
          (record) =>
              !record.permanent,
        )
        .toList();
  }

  //////////////////////////////////////////////////
  // EXPIRED BLACKLISTS
  //////////////////////////////////////////////////

  Future<List<
      CustomerBlacklistModel>>
      getExpiredBlacklists()
  async {

    final box =
        await CustomerBlacklistBoxService
            .openBox();

    return box.values

        .map(
          (data) =>
              CustomerBlacklistModel
                  .fromMap(
            Map<dynamic,
                dynamic>.from(
              data,
            ),
          ),
        )

        .where(
          (record) {

            if (record.permanent) {
              return false;
            }

            if (record.blockedUntil ==
                null) {
              return false;
            }

            return DateTime.now()
                .isAfter(
              record.blockedUntil!,
            );
          },
        )

        .toList();
  }
}