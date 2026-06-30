import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/backup_record_model.dart';

class BackupHistoryService {

  static const boxName =
      'backup_history';

  static final uuid =
      const Uuid();

  //////////////////////////////////////////////////
  // BOX
  //////////////////////////////////////////////////

  static Future<Box<Map>>
      _box() async {

    if(
    !Hive.isBoxOpen(
        boxName
    )){

      return await Hive
          .openBox<Map>(
          boxName
      );
    }

    return Hive.box<Map>(
        boxName
    );
  }

  //////////////////////////////////////////////////
  // SAVE RECORD
  //////////////////////////////////////////////////

  static Future<void>
      saveRecord({

    required String fileName,

    required String action,

    required String userId,

  }) async {

    final box=
        await _box();

    final record=

    BackupRecordModel(

      id:
      uuid.v4(),

      fileName:
      fileName,

      action:
      action,

      userId:
      userId,

      createdAt:
      DateTime.now(),
    );

    await box.put(

      record.id,

      record.toMap(),
    );
  }

  //////////////////////////////////////////////////
  // GET HISTORY
  //////////////////////////////////////////////////

  static Future<
      List<BackupRecordModel>>

  getHistory() async {

    final box=
        await _box();

    return box.values

        .map(

            (e)=>

            BackupRecordModel
                .fromMap(
                e)
    )

        .toList()

      ..sort(

            (a,b)=>

            b.createdAt
                .compareTo(
                a.createdAt),
      );
  }
}