class BackupRecordModel {

  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  final String id;

  final String fileName;

  final String action;

  final String userId;

  final DateTime createdAt;

  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  const BackupRecordModel({

    required this.id,

    required this.fileName,

    required this.action,

    required this.userId,

    required this.createdAt,
  });

  //////////////////////////////////////////////////
  // MAP
  //////////////////////////////////////////////////

  Map<String,dynamic>
      toMap(){

    return {

      'id':id,

      'fileName':fileName,

      'action':action,

      'userId':userId,

      'createdAt':
      createdAt
          .millisecondsSinceEpoch,
    };
  }

  //////////////////////////////////////////////////
  // FROM MAP
  //////////////////////////////////////////////////

  factory BackupRecordModel
      .fromMap(Map map){

    return BackupRecordModel(

      id:
      map['id'],

      fileName:
      map['fileName'],

      action:
      map['action'],

      userId:
      map['userId'],

      createdAt:
      DateTime
          .fromMillisecondsSinceEpoch(

          map['createdAt']
      ),
    );
  }
}