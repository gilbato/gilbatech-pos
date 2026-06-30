import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

//////////////////////////////////////////////////
// SETTINGS
//////////////////////////////////////////////////

import '../../settings/services/settings_service.dart';
import '../models/payment_model.dart';
//////////////////////////////////////////////////
// PRODUCTS
//////////////////////////////////////////////////

import '../../products/models/product_model.dart';
import '../../products/screens/barcode_scanner_screen.dart';
import '../../products/services/product_service.dart';

//////////////////////////////////////////////////
// PROVIDERS
//////////////////////////////////////////////////

import '../providers/cart_provider.dart';

//////////////////////////////////////////////////
// SERVICES
//////////////////////////////////////////////////

import '../services/sales_transaction_service.dart';

//////////////////////////////////////////////////
// THEME
//////////////////////////////////////////////////

import '../../../core/theme/app_colors.dart';

//////////////////////////////////////////////////
// WIDGETS
//////////////////////////////////////////////////

import '../widgets/barcode_search_widget.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/cart_panel.dart';
import '../widgets/checkout_dialog.dart';
import '../widgets/customer_card.dart';

class SalesScreen extends StatefulWidget {

  const SalesScreen({
    super.key,
  });

  @override
  State<SalesScreen> createState() =>
      _SalesScreenState();

}

class _SalesScreenState
extends State<SalesScreen>{

//////////////////////////////////////////////////
// STATE
//////////////////////////////////////////////////

String businessName='Gilbatech POS';
String currency='';

bool processing=false;

List<dynamic> heldCart=[];

//////////////////////////////////////////////////
// INIT
//////////////////////////////////////////////////

@override
void initState(){

  super.initState();

  loadSettings();

}

//////////////////////////////////////////////////
// LOAD SETTINGS
//////////////////////////////////////////////////

Future<void> loadSettings()
async{

try{

final business=

await SettingsService
.getBusinessSettings();

final currencyData=

await SettingsService
.getCurrencySettings();

if(
!mounted
){
return;
}

setState((){

businessName=

business[
'businessName'
]

??

business[
'shopName'
]

??

'Gilbatech POS';

currency=

currencyData[
'currencySymbol'
]

??

'TSh';

});

}catch(e){

debugPrint(
e.toString(),
);

}

}

//////////////////////////////////////////////////
// SCAN BARCODE
//////////////////////////////////////////////////

Future<void>
scanBarcode()
async{

final code=

await Navigator.push<String>(

context,

MaterialPageRoute(

builder:
(_)=>

const BarcodeScannerScreen(),

),

);

if(
code==null||
code.trim().isEmpty
){
return;
}

searchProduct(
code,
);

}

Future<void> searchProduct(
  String query,
) async {

  if (query.trim().isEmpty) {
    return;
  }

  final products =
      await ProductService.getProducts();

  if (!mounted) return;

  ProductModel? product;

  final clean =
      query
      .trim()
      .toLowerCase();

  try {

    product = products.firstWhere(

      (item) =>

      item.barcode
      .toLowerCase()
      .contains(clean)

      ||

      item.name
      .toLowerCase()
      .contains(clean),

    );

  } catch (_) {

    product = null;

  }

  if (product == null) {

    ScaffoldMessenger
        .of(context)
        .showSnackBar(

      const SnackBar(

        content: Text(
          'No matching products',
        ),

      ),

    );

    return;

  }

  context
      .read<CartProvider>()
      .addProduct(
        product,
      );

}

//////////////////////////////////////////////////
// HOLD
//////////////////////////////////////////////////

void holdSale(){

final cart=

context.read<
CartProvider>();

if(
cart.cart.isEmpty
){
return;
}

heldCart=

List.from(
cart.cart,
);

cart.clear();

}

//////////////////////////////////////////////////
// RECALL
//////////////////////////////////////////////////

void recallSale(){

final cart=

context.read<
CartProvider>();

if(
heldCart.isEmpty
){

ScaffoldMessenger
.of(context)
.showSnackBar(

const SnackBar(

content:
Text(
'No held sale',
),

),

);

return;

}

cart.clear();

for(
final item
in heldCart
){

cart.addExistingItem(
item,
);

}

heldCart.clear();

}

//////////////////////////////////////////////////
// CHECKOUT
//////////////////////////////////////////////////

Future<void> checkout() async {

  final cartProvider =
      context.read<CartProvider>();

//////////////////////////////////////////////////
// EMPTY CART
//////////////////////////////////////////////////

  if (
      cartProvider
      .cart
      .isEmpty
  ) {

    ScaffoldMessenger
        .of(context)
        .showSnackBar(

      const SnackBar(

        content:
        Text(
          'Cart is empty',
        ),

      ),

    );

    return;

  }

//////////////////////////////////////////////////
// OPEN CHECKOUT
//////////////////////////////////////////////////

  await showDialog(

    context: context,

    barrierDismissible: false,

    builder: (_) {

      return CheckoutDialog(

        total:
        cartProvider.total,

//////////////////////////////////////////////////
// COMPLETE
//////////////////////////////////////////////////

       onComplete: ({

  required List<PaymentModel> payments,

  required String customerId,

  required String customerName,

  required String customerPhone,

  required bool isCreditSale,

  required DateTime? dueDate,

  required double subtotal,

  required double discountAmount,

  required double taxAmount,

  required double grandTotal,

}) async {

  try {
//////////////////////////////////////////////////
// PREVENT DOUBLE CLICK
//////////////////////////////////////////////////

            if(processing){

              throw Exception(
                'Sale already processing',
              );

            }

            if(mounted){

              setState(() {

                processing=true;

              });

            }

//////////////////////////////////////////////////
// PROCESS SALE
//////////////////////////////////////////////////

            final sale =

await SalesTransactionService
.processSale(

  cashierId:
  'cashier001',

  cashierName:
  'Cashier',

  cashierRole:
  'cashier',

  //////////////////////////////////////////////////
  // TOTALS
  //////////////////////////////////////////////////

 subtotal:
subtotal,

taxAmount:
taxAmount,

discountAmount:
discountAmount,

total:
grandTotal,

 //////////////////////////////////////////////////
// CALCULATE PROFIT
//////////////////////////////////////////////////

profit: cartProvider.cart.fold(
  0.0,
  (sum, item) =>
      sum +
      (
        (item.product.sellingPrice -
         item.product.costPrice)
        *
        item.quantity
      ),
),
totalItems:
cartProvider.totalItems,

//////////////////////////////////////////////////
// CART ITEMS
//////////////////////////////////////////////////

cartItems:

cartProvider
.cart
.map(

(item) => {

  'productId':
  item.product.id,

  'productName':
  item.product.name,

  'barcode':
  item.product.barcode,

  'quantity':
  item.quantity,

  //////////////////////////////////////////////////
  // PRICING
  //////////////////////////////////////////////////

  'costPrice':
  item.product.costPrice,

  'price':
  item.product.sellingPrice,

  'sellingPrice':
  item.product.sellingPrice,

  //////////////////////////////////////////////////
  // PROFIT
  //////////////////////////////////////////////////

  'profit':

  (
    item.product.sellingPrice -
    item.product.costPrice
  )

  *

  item.quantity,

  //////////////////////////////////////////////////
  // TOTAL
  //////////////////////////////////////////////////

  'total':

  item.quantity *

  item.product.sellingPrice,

},

).toList(),
//////////////////////////////////////////////////
// PAYMENTS
//////////////////////////////////////////////////

payments: payments,

//////////////////////////////////////////////////
// CUSTOMER
//////////////////////////////////////////////////

customerId:
customerId,

customerName:
customerName,

customerPhone:
customerPhone,

isCreditSale:
isCreditSale,

dueDate:
dueDate,

notes: '',
);
//////////////////////////////////////////////////
// CLEAR CART
//////////////////////////////////////////////////

            cartProvider.clear();

//////////////////////////////////////////////////
// SUCCESS MESSAGE
//////////////////////////////////////////////////

            if(
            mounted
            ){

              ScaffoldMessenger
              .of(context)
              .showSnackBar(

                const SnackBar(

                  content:
                  Text(
                    'Sale completed successfully',
                  ),

                ),

              );

            }

//////////////////////////////////////////////////
// RETURN SALE
//////////////////////////////////////////////////

            return sale;

          }

          catch(e){

            throw Exception(
              e.toString(),
            );

          }

          finally{

            if(mounted){

              setState(() {

                processing=false;

              });

            }

          }

        },

      );

    },

  );

}

//////////////////////////////////////////////////
// BUILD
//////////////////////////////////////////////////

@override
Widget build(
BuildContext context,
){

return Scaffold(

backgroundColor:
AppColors.background,

appBar:

AppBar(

title:
Text(
businessName,
),

),

body:

Padding(

padding:
const EdgeInsets.all(
8,
),

child:

Column(

children:[

BarcodeSearchWidget(

onSearch:
searchProduct,

onScan:
scanBarcode,

),

const SizedBox(
height:10,
),

CustomerCard(

name:
'Walk-in Customer',

phone:
'-',

onTap:(){},

),

const SizedBox(
height:10,
),

Expanded(

child:

Consumer<CartProvider>(

builder:
(
context,
cart,
_,
){

return CartPanel(

cart:
cart.cart,

currency:
currency,

onHold:
holdSale,

onRecall:
recallSale,

onCheckout:
checkout,

onIncrease:
(item){

cart
.increaseQuantity(
item.product.id,
);

},

onDecrease:
(item){

cart
.decreaseQuantity(
item.product.id,
);

},

onRemove:
(item){

cart.removeItem(
item.product.id,
);

},

);

},

),

),

],

),

),

bottomNavigationBar:

Consumer<CartProvider>(

builder:
(
context,
cart,
_,
){

return BottomActionBar(

onHold:
holdSale,

onRecall:
recallSale,

onPay:

cart.cart.isEmpty
?(){}
:checkout,

total:

'$currency ${cart.total.toStringAsFixed(0)}',

);

},

),

);

}

}