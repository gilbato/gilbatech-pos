import 'package:flutter/material.dart';

import '../models/backup_record_model.dart';
import '../services/backup_history_service.dart';

class BackupHistoryScreen
    extends StatefulWidget {

  const BackupHistoryScreen({
    super.key,
  });

  @override
  State<BackupHistoryScreen>
      createState() =>
          _BackupHistoryScreenState();
}

class _BackupHistoryScreenState
    extends State<BackupHistoryScreen> {

  List<BackupRecordModel>
      records=[];

  bool loading=true;

  @override
  void initState(){

    super.initState();

    load();
  }

  Future<void>
      load() async {

    records=

    await BackupHistoryService
        .getHistory();

    if(!mounted)return;

    setState(() {

      loading=false;

    });
  }

  @override
  Widget build(
      BuildContext context){

    return Scaffold(

      appBar:AppBar(

        title:
        const Text(
            'Backup History'),
      ),

      body:

      loading

          ? const Center(

        child:
        CircularProgressIndicator(),
      )

          : ListView.builder(

        itemCount:
        records.length,

        itemBuilder:
            (
            context,
            index
            ){

          final item=
          records[index];

          return ListTile(

            leading:
            const Icon(
                Icons.history),

            title:
            Text(
                item.fileName),

            subtitle:
            Text(
                item.action),

            trailing:
            Text(

                item.createdAt
                    .toString()
            ),
          );
        },
      ),
    );
  }
}