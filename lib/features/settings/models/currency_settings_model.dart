class CurrencySettingsModel {

//////////////////////////////////////////////////
// FIELDS
//////////////////////////////////////////////////

  final String currencyCode;
  final String currencySymbol;
  final String currencyName;
  final int decimalPlaces;

//////////////////////////////////////////////////
// CONSTRUCTOR
//////////////////////////////////////////////////

  const CurrencySettingsModel({

    required this.currencyCode,
    required this.currencySymbol,
    required this.currencyName,
    required this.decimalPlaces,

  });

//////////////////////////////////////////////////
// TO MAP
//////////////////////////////////////////////////

  Map<String,dynamic> toMap(){

    return{

      'currencyCode':
          currencyCode,

      'currencySymbol':
          currencySymbol,

      'currencyName':
          currencyName,

      'decimalPlaces':
          decimalPlaces,

    };

  }

//////////////////////////////////////////////////
// FROM MAP
//////////////////////////////////////////////////

factory CurrencySettingsModel.fromMap(
Map<dynamic,dynamic>? map,
){

return CurrencySettingsModel(

currencyCode:
map?['currencyCode']
?.toString() ??
'TZS',

currencySymbol:
map?['currencySymbol']
?.toString() ??
'TSh',

currencyName:
map?['currencyName']
?.toString() ??
'Tanzanian Shilling',

decimalPlaces:
map?['decimalPlaces']
??0,

);

}

//////////////////////////////////////////////////
// EMPTY
//////////////////////////////////////////////////

factory CurrencySettingsModel.empty(){

return const CurrencySettingsModel(

currencyCode:
'TZS',

currencySymbol:
'TSh',

currencyName:
'Tanzanian Shilling',

decimalPlaces:
0,

);

}

//////////////////////////////////////////////////
// COPY WITH
//////////////////////////////////////////////////

CurrencySettingsModel copyWith({

String? currencyCode,
String? currencySymbol,
String? currencyName,
int? decimalPlaces,

}){

return CurrencySettingsModel(

currencyCode:
currencyCode ??
this.currencyCode,

currencySymbol:
currencySymbol ??
this.currencySymbol,

currencyName:
currencyName ??
this.currencyName,

decimalPlaces:
decimalPlaces ??
this.decimalPlaces,

);

}

}