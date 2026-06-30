import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/product_model.dart';

class ProductService {

////////////////////////////////////////////////////
/// CONFIG
////////////////////////////////////////////////////

ProductService._();

static const boxName=
'products_box';

static final Uuid _uuid=
const Uuid();

////////////////////////////////////////////////////
/// BOX
////////////////////////////////////////////////////

static Future<Box<Map>>
_openBox() async {

try{

if(
!Hive.isBoxOpen(
boxName,
)
){

return await Hive.openBox<Map>(
boxName,
);

}

return Hive.box<Map>(
boxName,
);

}catch(e){

throw Exception(
'Failed opening product box: $e',
);

}

}

////////////////////////////////////////////////////
/// BARCODE
////////////////////////////////////////////////////

static String
normalizeBarcode(
String barcode,
){

return barcode
.trim()
.toLowerCase();

}

////////////////////////////////////////////////////
/// CREATE PRODUCT
////////////////////////////////////////////////////

static ProductModel
createProduct({

required String name,
required String barcode,
required String category,
required String supplier,
required double costPrice,
required double sellingPrice,
required int stock,
required int minStock,

DateTime? expiryDate,

String imagePath='',

String createdBy=
'admin',

}){

return ProductModel(

id:
_uuid.v4(),

name:
name.trim(),

barcode:

normalizeBarcode(
barcode,
),

category:
category.trim(),

supplier:
supplier.trim(),

costPrice:
costPrice,

sellingPrice:
sellingPrice,

stock:
stock,

minStock:
minStock,

expiryDate:
expiryDate,

imagePath:
imagePath,

createdBy:
createdBy,

isActive:true,

createdAt:
DateTime.now(),

);

}

////////////////////////////////////////////////////
/// ADD PRODUCT
////////////////////////////////////////////////////

static Future<void>
addProduct({

required String name,
required String barcode,
required String category,
required String supplier,
required double costPrice,
required double sellingPrice,
required int stock,
required int minStock,

DateTime? expiryDate,

String imagePath='',

String createdBy='admin',

}) async {

try{

if(
name.trim().isEmpty
){

throw Exception(
'Product name required',
);

}

if(
stock<0
){

throw Exception(
'Stock cannot be negative',
);

}

if(
costPrice<0
||

sellingPrice<0
){

throw Exception(
'Price cannot be negative',
);

}

final existing=

await getProductByBarcode(
barcode,
);

if(
existing!=null
){

throw Exception(
'Barcode already exists',
);

}

final box=
await _openBox();

final product=

createProduct(

name:name,

barcode:
barcode,

category:
category,

supplier:
supplier,

costPrice:
costPrice,

sellingPrice:
sellingPrice,

stock:
stock,

minStock:
minStock,

expiryDate:
expiryDate,

imagePath:
imagePath,

createdBy:
createdBy,

);

await box.put(

product.id,

product.toMap(),

);

await box.flush();

}catch(e){

throw Exception(
'Add product failed: $e',
);

}

}

////////////////////////////////////////////////////
/// GET PRODUCTS
////////////////////////////////////////////////////

static Future<List<ProductModel>>
getProducts()
async{

try{

final box=
await _openBox();

return box.values.map(

(item){

return ProductModel
.fromMap(

Map<String,dynamic>
.from(item),

);

}

).toList()

..sort(

(a,b)=>

b.createdAt
.compareTo(

a.createdAt,

),

);

}catch(e){

debugPrint(
e.toString(),
);

return [];

}

}

////////////////////////////////////////////////////
/// GET PRODUCT
////////////////////////////////////////////////////

static Future<ProductModel?>
getProductById(
String id,
)
async{

try{

final box=
await _openBox();

final data=
box.get(id);

if(
data==null
){

return null;

}

return ProductModel
.fromMap(

Map<String,dynamic>
.from(data),

);

}catch(_){

return null;

}

}

////////////////////////////////////////////////////
/// GET BY BARCODE
////////////////////////////////////////////////////

static Future<ProductModel?>
getProductByBarcode(
String barcode,
)
async{

try{

final products=

await getProducts();

final code=

normalizeBarcode(
barcode,
);

return products.firstWhere(

(product)=>

normalizeBarcode(

product.barcode,

)

==

code,

);

}catch(_){

return null;

}

}

////////////////////////////////////////////////////
/// SALES SEARCH
////////////////////////////////////////////////////

static Future<List<ProductModel>>
searchForSale(
String query,
)
async{

try{

final products=

await getProducts();

final search=

query
.trim()
.toLowerCase();

if(
search.isEmpty
){

return products;

}

//////////////////////////////////////////////////
// BARCODE FIRST
//////////////////////////////////////////////////

final barcodeMatches=

products.where(

(product){

return

normalizeBarcode(

product.barcode,

)

==

normalizeBarcode(
search,
);

}

).toList();

if(
barcodeMatches
.isNotEmpty
){

return barcodeMatches;

}

//////////////////////////////////////////////////
// TEXT SEARCH
//////////////////////////////////////////////////

return products.where(

(product){

return

product.name
.toLowerCase()
.contains(search)

||

product.category
.toLowerCase()
.contains(search)

||

product.supplier
.toLowerCase()
.contains(search)

||

product.barcode
.toLowerCase()
.contains(search);

}

).toList();

}catch(_){

return [];

}

}

////////////////////////////////////////////////////
/// QUICK SALE PRODUCT
////////////////////////////////////////////////////

static Future<ProductModel?>
findSaleProduct(
String query,
)
async{

final products=

await searchForSale(
query,
);

if(
products.isEmpty
){

return null;

}

return products.first;

}

////////////////////////////////////////////////////
/// UPDATE
////////////////////////////////////////////////////

static Future<void>
updateProduct(
ProductModel product,
)
async{

final box=
await _openBox();

await box.put(

product.id,

product.copyWith(

updatedAt:
DateTime.now(),

).toMap(),

);

await box.flush();

}

////////////////////////////////////////////////////
/// DELETE
////////////////////////////////////////////////////

static Future<void>
deleteProduct(
String id,
)
async{

final box=
await _openBox();

await box.delete(
id,
);

await box.flush();

}

////////////////////////////////////////////////////
/// LOW STOCK
////////////////////////////////////////////////////

static Future<List<ProductModel>>
getLowStockProducts()
async{

final products=

await getProducts();

return products.where(

(p)=>

p.isLowStock,

).toList();

}

//////////////////////////////////////////////////
// GET ALL PRODUCTS
//////////////////////////////////////////////////

static Future<List<ProductModel>>
getAllProducts()
async{

return await getProducts();

}

//////////////////////////////////////////////////
// SEARCH PRODUCTS
//////////////////////////////////////////////////

static Future<List<ProductModel>>
searchProducts(
String query,
)
async{

final products=

await getProducts();

if(
query.trim().isEmpty
){

return products;

}

final search=

query
.toLowerCase()
.trim();

return products.where(

(product){

return

product.name
.toLowerCase()
.contains(search)

||

product.barcode
.toLowerCase()
.contains(search)

||

product.category
.toLowerCase()
.contains(search);

}

).toList();

}

//////////////////////////////////////////////////
// PRODUCT PROFIT
//////////////////////////////////////////////////

static double
calculateProductProfit(
ProductModel product,
){

return

(product.sellingPrice
-
product.costPrice)

*
product.stock;

}

////////////////////////////////////////////////////
/// EXPIRED
////////////////////////////////////////////////////

static Future<List<ProductModel>>
getExpiredProducts()
async{

final products=

await getProducts();

return products.where(

(p)=>

p.isExpired,

).toList();

}

/////////////////////////////////////////////////////
/// STATS
////////////////////////////////////////////////////

static Future<int>
getTotalProducts()
async{

return (

await getProducts()

).length;

}

static Future<double>
getTotalStockValue()
async{

final products=

await getProducts();

return products.fold<double>(

0.0,

(
double total,
p,
){

return total +
p.stockValue;

},

);

}

static Future<double>
getTotalStockProfit()
async{

final products=

await getProducts();

return products.fold<double>(

0.0,

(
double total,
p,
){

return total +
p.expectedProfit;

},

);

}

}