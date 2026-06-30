import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// MODELS
//////////////////////////////////////////////////

import '../models/audit_log_model.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../services/audit_log_service.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import '../widgets/audit_log_card.dart';

//////////////////////////////////////////////////
// DASHBOARD
//////////////////////////////////////////////////

import '../../dashboard/utils/dashboard_constants.dart';

class AuditLogsScreen
    extends StatefulWidget {

  const AuditLogsScreen({
    super.key,
  });

  @override
  State<AuditLogsScreen>
      createState() =>
          _AuditLogsScreenState();
}

class _AuditLogsScreenState
    extends State<AuditLogsScreen> {

  //////////////////////////////////////////////////
  // DATA
  //////////////////////////////////////////////////

  List<AuditLogModel>
      allLogs = [];

  List<AuditLogModel>
      filteredLogs = [];

  //////////////////////////////////////////////////
  // STATE
  //////////////////////////////////////////////////

  bool loading = true;

  String selectedFilter =
      'ALL';

  //////////////////////////////////////////////////
  // SEARCH
  //////////////////////////////////////////////////

  final searchController =
      TextEditingController();

  //////////////////////////////////////////////////
  // FILTERS
  //////////////////////////////////////////////////

  final filters = [

    'ALL',
    'SALES',
    'SECURITY',
    'CREDIT',
    'REFUND',
    'SYSTEM',
    'HIGH',
  ];

  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState(){

    super.initState();

    loadLogs();

    searchController
        .addListener(
      applyFilters,
    );
  }

  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  @override
  void dispose(){

    searchController
        .removeListener(
      applyFilters,
    );

    searchController
        .dispose();

    super.dispose();
  }

  //////////////////////////////////////////////////
  // LOAD
  //////////////////////////////////////////////////

  Future<void>
      loadLogs() async {

    try {

      setState(() {

        loading=true;

      });

      final logs=

      await AuditLogService
          .getLogs();

      if(!mounted){
        return;
      }

      allLogs=logs;

      applyFilters();

    } catch (_) {

      if(!mounted){
        return;
      }

      setState(() {

        loading=false;

      });
    }
  }

  //////////////////////////////////////////////////
  // FILTER
  //////////////////////////////////////////////////

  void applyFilters(){

    final search =

    searchController.text

        .trim()

        .toLowerCase();

    List<AuditLogModel>
    result=

    List.from(
        allLogs);

    //////////////////////////////////////////////////
    // CATEGORY
    //////////////////////////////////////////////////

    if(
    selectedFilter
        !=
        'ALL'
    ){

      if(
      selectedFilter
          ==
          'HIGH'
      ){

        result=result.where(

              (log){

            return log
                .isHighSeverity;
          },

        ).toList();

      }else{

        result=result.where(

              (log){

            return

                log.category
                    .toLowerCase()

                    ==

                    selectedFilter
                        .toLowerCase();

          },

        ).toList();
      }
    }

    //////////////////////////////////////////////////
    // SEARCH
    //////////////////////////////////////////////////

    if(
    search
        .isNotEmpty
    ){

      result=result.where(

            (log){

          return

          log.action
              .toLowerCase()
              .contains(
              search)

              ||

              log.description
                  .toLowerCase()
                  .contains(
                  search)

              ||

              log.userName
                  .toLowerCase()
                  .contains(
                  search)

              ||

              log.module
                  .toLowerCase()
                  .contains(
                  search);

        },

      ).toList();
    }

    setState(() {

      filteredLogs=
          result;

      loading=
      false;

    });
  }

  //////////////////////////////////////////////////
  // STATS
  //////////////////////////////////////////////////

  int get highRiskCount {

    return allLogs.where(

          (e){

        return e
            .isHighSeverity;

      },

    ).length;
  }

  int get securityCount {

    return allLogs.where(

          (e){

        return e
            .isSecurityEvent;

      },

    ).length;
  }

  //////////////////////////////////////////////////
  // FILTER CHIP
  //////////////////////////////////////////////////

  Widget buildFilter(
      String value){

    final selected=

        selectedFilter
            ==
            value;

    return Padding(

      padding:

      const EdgeInsets.only(
          right:10),

      child:

      ChoiceChip(

        label:
        Text(value),

        selected:
        selected,

        selectedColor:
        AppColors.primary,

        labelStyle:

        TextStyle(

          color:

          selected

              ?

          Colors.white

              :

          Colors.black,
        ),

        onSelected:(_){

          setState(() {

            selectedFilter=
                value;
          });

          applyFilters();
        },
      ),
    );
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
      BuildContext context){

    return Scaffold(

      backgroundColor:

      DashboardConstants
          .backgroundColor,

      appBar:AppBar(

        title:
        const Text(
            'Audit Governance'),

        actions:[

          IconButton(

            onPressed:
            loadLogs,

            icon:
            const Icon(
                Icons.refresh),
          ),

          IconButton(

            onPressed:()async{

              await AuditLogService
                  .clearLogs();

              await loadLogs();

            },

            icon:
            const Icon(
                Icons.delete_outline),
          )
        ],
      ),

      body:

      loading

          ?

      const Center(

        child:
        CircularProgressIndicator(),
      )

          :

      Column(

        children:[

          //////////////////////////////////////////////////
          // SUMMARY
          //////////////////////////////////////////////////

          Padding(

            padding:
            const EdgeInsets.all(
                16),

            child:
            Row(

              children:[

                Expanded(

                  child:
                  Card(

                    child:
                    ListTile(

                      title:
                      Text(

                          allLogs
                              .length
                              .toString()),

                      subtitle:
                      const Text(
                          'Total'),
                    ),
                  ),
                ),

                Expanded(

                  child:
                  Card(

                    child:
                    ListTile(

                      title:
                      Text(

                          highRiskCount
                              .toString()),

                      subtitle:
                      const Text(
                          'High Risk'),
                    ),
                  ),
                ),

                Expanded(

                  child:
                  Card(

                    child:
                    ListTile(

                      title:
                      Text(

                          securityCount
                              .toString()),

                      subtitle:
                      const Text(
                          'Security'),
                    ),
                  ),
                ),
              ],
            ),
          ),

          //////////////////////////////////////////////////
          // SEARCH
          //////////////////////////////////////////////////

          Padding(

            padding:

            const EdgeInsets.symmetric(
                horizontal:16),

            child:
            TextField(

              controller:
              searchController,

              decoration:

              InputDecoration(

                hintText:
                'Search logs',

                prefixIcon:
                const Icon(
                    Icons.search),

                filled:true,

                fillColor:
                Colors.white,
              ),
            ),
          ),

          const SizedBox(
              height:12),

          //////////////////////////////////////////////////
          // FILTERS
          //////////////////////////////////////////////////

          SizedBox(

            height:50,

            child:
            ListView(

              scrollDirection:
              Axis.horizontal,

              padding:
              const EdgeInsets.symmetric(
                  horizontal:16),

              children:

              filters.map(

                    (e){

                  return buildFilter(
                      e);

                },

              ).toList(),
            ),
          ),

          //////////////////////////////////////////////////
          // LOGS
          //////////////////////////////////////////////////

          Expanded(

            child:

            filteredLogs
                .isEmpty

                ?

            const Center(

              child:
              Text(
                  'No logs'),
            )

                :

            RefreshIndicator(

              onRefresh:
              loadLogs,

              child:
              ListView.builder(

                padding:
                const EdgeInsets.all(
                    16),

                itemCount:
                filteredLogs.length,

                itemBuilder:
                    (
                    context,
                    index
                    ){

                  return AuditLogCard(

                    log:
                    filteredLogs[
                    index],
                  );
                },
              ),
            ),
          )
        ],
      ),
    );
  }
}