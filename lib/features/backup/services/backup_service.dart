import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

//////////////////////////////////////////////////
// HISTORY
//////////////////////////////////////////////////

import 'backup_history_service.dart';

//////////////////////////////////////////////////
// AUTH
//////////////////////////////////////////////////

import '../../auth/services/auth_service.dart';

class BackupService {

  //////////////////////////////////////////////////
  // CREATE BACKUP
  //////////////////////////////////////////////////

  static Future<File>
      createBackup() async {

    try {

      //////////////////////////////////////////////////
      // APP DIRECTORY
      //////////////////////////////////////////////////

      final directory =

          await getApplicationDocumentsDirectory();

      //////////////////////////////////////////////////
      // TIMESTAMP
      //////////////////////////////////////////////////

      final timestamp =

          DateFormat(
            'yyyyMMdd_HHmmss',
          ).format(
            DateTime.now(),
          );

      //////////////////////////////////////////////////
      // ZIP PATH
      //////////////////////////////////////////////////

      final zipPath =

          '${directory.path}/gilbatech_backup_$timestamp.zip';

      //////////////////////////////////////////////////
      // ZIP ENCODER
      //////////////////////////////////////////////////

      final encoder =
          ZipFileEncoder();

      encoder.create(
        zipPath,
      );

      //////////////////////////////////////////////////
      // ADD FILES
      //////////////////////////////////////////////////

      final files =
          directory.listSync(
            recursive: true,
          );

      for (
        final item
        in files
      ) {

        //////////////////////////////////////////////////
        // FILE ONLY
        //////////////////////////////////////////////////

        if (
            item is File
        ) {

          final path =
              item.path
                  .toLowerCase();

          //////////////////////////////////////////////////
          // SKIP OLD ZIPS
          //////////////////////////////////////////////////

          if (
              path.endsWith(
                  '.zip')
          ) {

            continue;
          }

          //////////////////////////////////////////////////
          // SKIP TEMP FILES
          //////////////////////////////////////////////////

          if (
              path.contains(
                  'cache')
          ) {

            continue;
          }

          encoder.addFile(
            item,
          );
        }
      }

      //////////////////////////////////////////////////
      // CLOSE ZIP
      //////////////////////////////////////////////////

      encoder.close();

      final backupFile =
          File(
            zipPath,
          );

      //////////////////////////////////////////////////
      // SAVE HISTORY
      //////////////////////////////////////////////////

      final currentUser =
          await AuthService
              .getCurrentUser();

      await BackupHistoryService
          .saveRecord(

        fileName:
            backupFile.uri
                .pathSegments
                .last,

        action:
            'EXPORT',

        userId:

            currentUser?.id
            ??
            'unknown',
      );

      return backupFile;

    } catch (e) {

      throw Exception(
        'Backup creation failed: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // EXPORT
  //////////////////////////////////////////////////

  static Future<void>
      exportBackup() async {

    try {

      final backupFile =

          await createBackup();

      await Share.shareXFiles(

        [

          XFile(
            backupFile.path,
          ),
        ],

        subject:
            'Gilbatech POS Backup',

        text:
            '''
Business backup generated successfully.

File:
${backupFile.uri.pathSegments.last}

Please store safely.
''',
      );

    } catch (e) {

      throw Exception(
        'Export failed: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // DELETE OLD BACKUPS
  //////////////////////////////////////////////////

  static Future<void>
      cleanOldBackups({

    int keep = 5,

  }) async {

    final directory =

        await getApplicationDocumentsDirectory();

    final backups =

        directory

            .listSync()

            .where(

              (e) =>

                  e.path.contains(
                    'gilbatech_backup',
                  ),
            )

            .toList();

    backups.sort(

      (a,b) =>

          File(
            b.path,
          )

              .lastModifiedSync()

              .compareTo(

            File(
              a.path,
            ).lastModifiedSync(),
          ),
    );

    if (
        backups.length <= keep
    ) {

      return;
    }

    for (

      int i = keep;

      i < backups.length;

      i++

    ) {

      try {

        await File(
          backups[i].path,
        ).delete();

      } catch (_) {}
    }
  }
}