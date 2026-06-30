import 'package:flutter/material.dart';

//////////////////////////////////////////////////
// CORE
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

import '../../settings/services/currency_settings_service.dart';

class CurrencySettingsScreen
    extends StatefulWidget {
  const CurrencySettingsScreen({
    super.key,
  });

  @override
  State<CurrencySettingsScreen>
      createState() =>
          _CurrencySettingsScreenState();
}

class _CurrencySettingsScreenState
    extends State<CurrencySettingsScreen> {
  //////////////////////////////////////////////////
  // VARIABLES
  //////////////////////////////////////////////////

  bool isSaving = false;

  String selectedCurrency =
      'TZS';

  String selectedSymbol =
      'TSh';

  //////////////////////////////////////////////////
// AFRICAN CURRENCIES
//////////////////////////////////////////////////

final List<Map<String, String>> currencies = [

  // East Africa
  {
    'code':'TZS',
    'symbol':'TSh',
    'name':'Tanzanian Shilling',
  },

  {
    'code':'KES',
    'symbol':'KSh',
    'name':'Kenyan Shilling',
  },

  {
    'code':'UGX',
    'symbol':'USh',
    'name':'Ugandan Shilling',
  },

  {
    'code':'RWF',
    'symbol':'RF',
    'name':'Rwandan Franc',
  },

  {
    'code':'BIF',
    'symbol':'FBu',
    'name':'Burundian Franc',
  },

  {
    'code':'ETB',
    'symbol':'Br',
    'name':'Ethiopian Birr',
  },

  {
    'code':'SOS',
    'symbol':'Sh.So.',
    'name':'Somali Shilling',
  },

  {
    'code':'DJF',
    'symbol':'Fdj',
    'name':'Djiboutian Franc',
  },

  {
    'code':'ERN',
    'symbol':'Nfk',
    'name':'Eritrean Nakfa',
  },

  {
    'code':'SSP',
    'symbol':'SSP',
    'name':'South Sudanese Pound',
  },

  // Central Africa

  {
    'code':'CDF',
    'symbol':'FC',
    'name':'Congolese Franc',
  },

  {
    'code':'XAF',
    'symbol':'FCFA',
    'name':'Central African CFA Franc',
  },

  // West Africa

  {
    'code':'NGN',
    'symbol':'₦',
    'name':'Nigerian Naira',
  },

  {
    'code':'GHS',
    'symbol':'₵',
    'name':'Ghanaian Cedi',
  },

  {
    'code':'SLL',
    'symbol':'Le',
    'name':'Sierra Leone Leone',
  },

  {
    'code':'LRD',
    'symbol':'L\$',
    'name':'Liberian Dollar',
  },

  {
    'code':'GMD',
    'symbol':'D',
    'name':'Gambian Dalasi',
  },

  {
    'code':'GNF',
    'symbol':'FG',
    'name':'Guinean Franc',
  },

  {
    'code':'CVE',
    'symbol':'Esc',
    'name':'Cape Verde Escudo',
  },

  {
    'code':'XOF',
    'symbol':'CFA',
    'name':'West African CFA Franc',
  },

  // Southern Africa

  {
    'code':'ZAR',
    'symbol':'R',
    'name':'South African Rand',
  },

  {
    'code':'ZMW',
    'symbol':'ZK',
    'name':'Zambian Kwacha',
  },

  {
    'code':'MWK',
    'symbol':'MK',
    'name':'Malawian Kwacha',
  },

  {
    'code':'MZN',
    'symbol':'MT',
    'name':'Mozambican Metical',
  },

  {
    'code':'AOA',
    'symbol':'Kz',
    'name':'Angolan Kwanza',
  },

  {
    'code':'BWP',
    'symbol':'P',
    'name':'Botswana Pula',
  },

  {
    'code':'NAD',
    'symbol':'N\$',
    'name':'Namibian Dollar',
  },

  {
    'code':'SZL',
    'symbol':'E',
    'name':'Eswatini Lilangeni',
  },

  {
    'code':'LSL',
    'symbol':'L',
    'name':'Lesotho Loti',
  },

  // North Africa

  {
    'code':'EGP',
    'symbol':'£',
    'name':'Egyptian Pound',
  },

  {
    'code':'MAD',
    'symbol':'DH',
    'name':'Moroccan Dirham',
  },

  {
    'code':'DZD',
    'symbol':'DA',
    'name':'Algerian Dinar',
  },

  {
    'code':'TND',
    'symbol':'DT',
    'name':'Tunisian Dinar',
  },

  {
    'code':'LYD',
    'symbol':'LD',
    'name':'Libyan Dinar',
  },

  {
    'code':'SDG',
    'symbol':'SDG',
    'name':'Sudanese Pound',
  },

  {
    'code':'MRU',
    'symbol':'UM',
    'name':'Mauritanian Ouguiya',
  },

  // Islands

  {
    'code':'SCR',
    'symbol':'SR',
    'name':'Seychellois Rupee',
  },

  {
    'code':'MUR',
    'symbol':'Rs',
    'name':'Mauritian Rupee',
  },

  {
    'code':'KMF',
    'symbol':'CF',
    'name':'Comorian Franc',
  },

  {
    'code':'MGA',
    'symbol':'Ar',
    'name':'Malagasy Ariary',
  },

];
  //////////////////////////////////////////////////
  // INIT
  //////////////////////////////////////////////////

  @override
  void initState() {
    super.initState();

    loadCurrencySettings();
  }

  //////////////////////////////////////////////////
  // LOAD SETTINGS
  //////////////////////////////////////////////////

  Future<void>
      loadCurrencySettings() async {
    try {
      final settings =
          await CurrencySettingsService
              .getCurrencySettings();

      if (!mounted) {
        return;
      }

      setState(() {
        selectedCurrency =
            settings['currency'] ??
                'TZS';

        selectedSymbol =
            settings[
                    'currencySymbol'] ??
                'TSh';
      });
    } catch (e) {
      debugPrint(
        'Currency load error: $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // SAVE SETTINGS
  //////////////////////////////////////////////////

  Future<void>
      saveCurrencySettings() async {
    setState(() {
      isSaving = true;
    });

    try {
      await CurrencySettingsService
          .saveCurrencySettings(
        currency:
            selectedCurrency,

        currencySymbol:
            selectedSymbol,
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Currency updated successfully',
          ),
        ),
      );

      Navigator.pop(
        context,
        true,
      );
    } catch (e) {
      debugPrint(
        'Currency save error: $e',
      );
    }

    if (!mounted) {
      return;
    }

    setState(() {
      isSaving = false;
    });
  }

  //////////////////////////////////////////////////
  // HEADER CARD
  //////////////////////////////////////////////////

  Widget buildHeaderCard() {
    return Container(
      width: double.infinity,

      padding:
          const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(30),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(alpha:
              0.04,
            ),

            blurRadius: 6,

            offset:
                const Offset(0, 5),
          ),
        ],
      ),

      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,

            decoration: BoxDecoration(
              color:
                  AppColors.primary
                      .withValues(alpha:0.08),

              shape:
                  BoxShape.circle,
            ),

            child: const Icon(
              Icons.currency_exchange,

              size: 60,

              color:
                  AppColors.primary,
            ),
          ),

          const SizedBox(height: 20),

          Text(
            selectedCurrency,

            style: const TextStyle(
              fontSize: 34,

              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            selectedSymbol,

            style: TextStyle(
              fontSize: 24,

              color:
                  AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  //////////////////////////////////////////////////
  // CURRENCY CARD
  //////////////////////////////////////////////////

  Widget buildCurrencyCard() {
    return Container(
      padding:
          const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius:
            BorderRadius.circular(30),

        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(alpha:
              0.04,
            ),

            blurRadius: 6,

            offset:
                const Offset(0, 5),
          ),
        ],
      ),

      child:
          DropdownButtonFormField<
              Map<String, String>>(
        isExpanded: true,

        initialValue:
            currencies.firstWhere(
          (currency) =>
              currency['code'] ==
              selectedCurrency,
        ),

        decoration: InputDecoration(
          labelText:
              'Select Currency',

          prefixIcon: const Icon(
            Icons.attach_money,

            color:
                AppColors.primary,
          ),

          filled: true,

          fillColor:
              AppColors.primary
                  .withValues(alpha:0.04),

          border:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
              20,
            ),

            borderSide:
                BorderSide.none,
          ),
        ),

        items:
            currencies.map(
          (currency) {
            return DropdownMenuItem<
                Map<String, String>>(
              value: currency,

              child: Text(
                '${currency['code']} - ${currency['name']}',
              ),
            );
          },
        ).toList(),

        onChanged: (currency) {
          if (currency == null) {
            return;
          }

          setState(() {
            selectedCurrency =
                currency['code']!;

            selectedSymbol =
                currency['symbol']!;
          });
        },
      ),
    );
  }

  //////////////////////////////////////////////////
  // SAVE BUTTON
  //////////////////////////////////////////////////

  Widget buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 60,

      child: ElevatedButton.icon(
        onPressed:
            isSaving
                ? null
                : saveCurrencySettings,

        icon:
            isSaving
                ? const SizedBox(
                    width: 22,
                    height: 22,

                    child:
                        CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(
                    Icons.save,
                  ),

        label: Text(
          isSaving
              ? 'SAVING...'
              : 'SAVE SETTINGS',

          style: const TextStyle(
            fontSize: 18,

            fontWeight:
                FontWeight.bold,
          ),
        ),

        style:
            ElevatedButton.styleFrom(
          backgroundColor:
              AppColors.primary,

          foregroundColor:
              Colors.white,

          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              22,
            ),
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////
  // BUILD
  //////////////////////////////////////////////////

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          AppColors.background,

      appBar: AppBar(
        elevation: 0,

        centerTitle: true,

        backgroundColor:
            AppColors.primary,

        title: const Text(
          'Currency Settings',
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(20),

          child: Column(
            children: [
              buildHeaderCard(),

              const SizedBox(
                height: 20,
              ),

              buildCurrencyCard(),

              const SizedBox(
                height: 30,
              ),

              buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }
}