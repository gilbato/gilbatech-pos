class AuditLogModel {

  //////////////////////////////////////////////////
  // IDENTIFICATION
  //////////////////////////////////////////////////

  final String id;

  //////////////////////////////////////////////////
  // USER
  //////////////////////////////////////////////////

  final String userId;
  final String userName;
  final String userRole;

  //////////////////////////////////////////////////
  // ACTION
  //////////////////////////////////////////////////

  final String action;
  final String module;
  final String description;

  //////////////////////////////////////////////////
  // ENTITY
  //////////////////////////////////////////////////

  final String entityType;
  final String entityId;
  final String entityName;

  //////////////////////////////////////////////////
  // TRANSACTION
  //////////////////////////////////////////////////

  final String transactionStatus;

  //////////////////////////////////////////////////
  // REFERENCES
  //////////////////////////////////////////////////

  final String referenceId;

  //////////////////////////////////////////////////
  // DEVICE
  //////////////////////////////////////////////////

  final String deviceId;

  //////////////////////////////////////////////////
  // GOVERNANCE
  //////////////////////////////////////////////////

  final String severity;
  final String category;
  final bool requiresAttention;

  //////////////////////////////////////////////////
  // NETWORK
  //////////////////////////////////////////////////

  final String ipAddress;

  //////////////////////////////////////////////////
  // EXTRA
  //////////////////////////////////////////////////

  final Map<String,dynamic>
      metadata;

  //////////////////////////////////////////////////
  // DATES
  //////////////////////////////////////////////////

  final DateTime createdAt;
  final DateTime? updatedAt;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const AuditLogModel({

    required this.id,

    required this.userId,
    required this.userName,
    required this.userRole,

    required this.action,
    required this.module,
    required this.description,

    required this.entityType,
    required this.entityId,
    required this.entityName,

    required this.transactionStatus,

    required this.referenceId,

    required this.deviceId,

    required this.severity,
    required this.category,
    required this.requiresAttention,

    required this.ipAddress,

    required this.metadata,

    required this.createdAt,

    this.updatedAt,
  });

  //////////////////////////////////////////////////
  // HELPERS
  //////////////////////////////////////////////////

  static String safeString(
      dynamic value){

    return
        value
            ?.toString()
            .trim()

            ??

            '';
  }

  static bool safeBool(
      dynamic value){

    if(
    value is bool
    ){

      return value;
    }

    return safeString(
        value)

        .toLowerCase()

        ==

        'true';
  }

  static DateTime?
  safeDate(
      dynamic value){

    try{

      if(
      value==null
      ){

        return null;
      }

      if(
      value is int
      ){

        return DateTime
            .fromMillisecondsSinceEpoch(
            value);
      }

      return DateTime.parse(
          value.toString());

    }catch(_){

      return null;
    }
  }

  static Map<String,dynamic>
  safeMap(
      dynamic value){

    try{

      if(
      value is Map
      ){

        return Map<String,
            dynamic>.from(
            value);
      }

      return {};

    }catch(_){

      return {};
    }
  }

  //////////////////////////////////////////////////
  // GETTERS
  //////////////////////////////////////////////////

  bool get isHighSeverity {

    return

        severity
            .toLowerCase()

            ==

            'high'

            ||

            severity
                .toLowerCase()

                ==

                'critical';
  }

  bool get isFailed {

    return

        transactionStatus
            .toLowerCase()

            ==

            'failed';
  }

  bool get isSecurityEvent {

    return

        category
            .toLowerCase()

            ==

            'security';
  }

  bool get isCreditEvent {

    return

        category
            .toLowerCase()

            ==

            'credit';
  }

  //////////////////////////////////////////////////
  // MAP
  //////////////////////////////////////////////////

  Map<String,dynamic>
      toMap(){

    return {

      'id':id,

      'userId':userId,
      'userName':userName,
      'userRole':userRole,

      'action':action,
      'module':module,
      'description':description,

      'entityType':entityType,
      'entityId':entityId,
      'entityName':entityName,

      'transactionStatus':
      transactionStatus,

      'referenceId':
      referenceId,

      'deviceId':
      deviceId,

      'severity':
      severity,

      'category':
      category,

      'requiresAttention':
      requiresAttention,

      'ipAddress':
      ipAddress,

      'metadata':
      metadata,

      'createdAt':

      createdAt
          .millisecondsSinceEpoch,

      'updatedAt':

      updatedAt
          ?.millisecondsSinceEpoch,
    };
  }

  //////////////////////////////////////////////////
  // FROM MAP
  //////////////////////////////////////////////////

  factory AuditLogModel
      .fromMap(
      Map map){

    return AuditLogModel(

      id:
      safeString(
          map['id']),

      userId:
      safeString(
          map['userId']),

      userName:
      safeString(
          map['userName']),

      userRole:
      safeString(
          map['userRole']),

      action:
      safeString(
          map['action']),

      module:
      safeString(
          map['module']),

      description:
      safeString(
          map['description']),

      entityType:
      safeString(
          map['entityType']),

      entityId:
      safeString(
          map['entityId']),

      entityName:
      safeString(
          map['entityName']),

      transactionStatus:

      safeString(
          map[
          'transactionStatus'])

          .isEmpty

          ?

      'completed'

          :

      safeString(
          map[
          'transactionStatus']),

      referenceId:
      safeString(
          map[
          'referenceId']),

      deviceId:
      safeString(
          map[
          'deviceId']),

      severity:

      safeString(
          map['severity'])

          .isEmpty

          ?

      'info'

          :

      safeString(
          map[
          'severity']),

      category:

      safeString(
          map['category'])

          .isEmpty

          ?

      'general'

          :

      safeString(
          map[
          'category']),

      requiresAttention:

      safeBool(
          map[
          'requiresAttention']),

      ipAddress:
      safeString(
          map[
          'ipAddress']),

      metadata:
      safeMap(
          map[
          'metadata']),

      createdAt:

      safeDate(
          map[
          'createdAt'])

          ??

      DateTime.now(),

      updatedAt:

      safeDate(
          map[
          'updatedAt']),
    );
  }

  //////////////////////////////////////////////////
  // COPY
  //////////////////////////////////////////////////

  AuditLogModel copyWith({

    String? action,

    String? description,

    Map<String,dynamic>?
    metadata,

    DateTime? updatedAt,

  }){

    return AuditLogModel(

      id:id,

      userId:userId,
      userName:userName,
      userRole:userRole,

      action:
      action
          ??
          this.action,

      module:module,

      description:
      description
          ??
          this.description,

      entityType:
      entityType,

      entityId:
      entityId,

      entityName:
      entityName,

      transactionStatus:
      transactionStatus,

      referenceId:
      referenceId,

      deviceId:
      deviceId,

      severity:
      severity,

      category:
      category,

      requiresAttention:
      requiresAttention,

      ipAddress:
      ipAddress,

      metadata:
      metadata
          ??
          this.metadata,

      createdAt:
      createdAt,

      updatedAt:
      updatedAt,
    );
  }

  //////////////////////////////////////////////////
  // EMPTY
  //////////////////////////////////////////////////

  factory AuditLogModel.empty(){

    return AuditLogModel(

      id:'',

      userId:'',
      userName:'',
      userRole:'',

      action:'',
      module:'',
      description:'',

      entityType:'',
      entityId:'',
      entityName:'',

      transactionStatus:
      'completed',

      referenceId:'',

      deviceId:'',

      severity:'info',

      category:'general',

      requiresAttention:
      false,

      ipAddress:'',

      metadata:{},

      createdAt:
      DateTime.now(),

      updatedAt:
      null,
    );
  }
}