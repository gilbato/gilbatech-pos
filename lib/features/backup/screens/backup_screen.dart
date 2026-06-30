import 'package:flutter/material.dart';

import '../services/backup_service.dart';

class BackupScreen
    extends StatefulWidget {

  const BackupScreen({
    super.key,
  });

  @override
  State<BackupScreen>
      createState() =>
          _BackupScreenState();
}

class _BackupScreenState
    extends State<BackupScreen> {

  bool loading=false;

  Future<void>
      exportBackup() async {

    setState(() {

      loading=true;

    });

    try {

      await BackupService
          .exportBackup();

    } catch (_) {

      if (!mounted) return;

      ScaffoldMessenger.of(
              context)

          .showSnackBar(

        const SnackBar(

          content:
              Text(
            'Backup failed',
          ),
        ),
      );
    }

    if (!mounted) return;

    setState(() {

      loading=false;

    });
  }

  @override
  Widget build(
      BuildContext context){

    return Scaffold(

      appBar: AppBar(

        title:
            const Text(
          'Backup',
        ),
      ),

      body: Center(

        child: Padding(

          padding:
              const EdgeInsets.all(
            24,
          ),

          child: Column(

            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [

              const Icon(

                Icons.backup,

                size:100,
              ),

              const SizedBox(
                height:20,
              ),

              const Text(

                'Export Business Backup',

                style: TextStyle(

                  fontSize:22,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height:15,
              ),

              const Text(

                'Generate a backup file and send it manually using email.',

                textAlign:
                    TextAlign.center,
              ),

              const SizedBox(
                height:30,
              ),

              SizedBox(

                width:
                    double.infinity,

                height:55,

                child:
                    ElevatedButton.icon(

                  onPressed:

                      loading

                          ? null

                          : exportBackup,

                  icon:

                      const Icon(
                    Icons.email,
                  ),

                  label:

                      Text(

                    loading

                        ? 'Preparing...'

                        : 'Export to Email',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}