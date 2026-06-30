class CustomerBlacklistModel {

  //////////////////////////////////////////////////
  // CUSTOMER
  //////////////////////////////////////////////////

  final String customerPhone;

  final String customerName;

  //////////////////////////////////////////////////
  // BLACKLIST
  //////////////////////////////////////////////////

  final String reason;

  final bool permanent;

  final DateTime? blockedUntil;

  //////////////////////////////////////////////////
  // AUDIT
  //////////////////////////////////////////////////

  final String createdBy;

  final DateTime createdAt;

  const CustomerBlacklistModel({

    required this.customerPhone,

    required this.customerName,

    required this.reason,

    required this.permanent,

    required this.blockedUntil,

    required this.createdBy,

    required this.createdAt,
  });

  //////////////////////////////////////////////////
  // STATUS
  //////////////////////////////////////////////////

  bool get isActive {

    if (permanent) {
      return true;
    }

    if (blockedUntil == null) {
      return false;
    }

    return DateTime.now()
        .isBefore(
      blockedUntil!,
    );
  }

  //////////////////////////////////////////////////
  // MAP
  //////////////////////////////////////////////////

  Map<String, dynamic> toMap() {

    return {

      'customerPhone':
          customerPhone,

      'customerName':
          customerName,

      'reason':
          reason,

      'permanent':
          permanent,

      'blockedUntil':
          blockedUntil
              ?.millisecondsSinceEpoch,

      'createdBy':
          createdBy,

      'createdAt':
          createdAt
              .millisecondsSinceEpoch,
    };
  }

  factory CustomerBlacklistModel
      .fromMap(
    Map<dynamic, dynamic> map,
  ) {

    return CustomerBlacklistModel(

      customerPhone:
          map['customerPhone']
                  ?.toString() ??
              '',

      customerName:
          map['customerName']
                  ?.toString() ??
              '',

      reason:
          map['reason']
                  ?.toString() ??
              '',

      permanent:
          map['permanent'] ??
              false,

      blockedUntil:
          map['blockedUntil'] ==
                  null
              ? null
              : DateTime
                  .fromMillisecondsSinceEpoch(
                  map[
                      'blockedUntil'],
                ),

      createdBy:
          map['createdBy']
                  ?.toString() ??
              '',

      createdAt:
          DateTime
              .fromMillisecondsSinceEpoch(
        map['createdAt'] ?? 0,
      ),
    );
  }
}