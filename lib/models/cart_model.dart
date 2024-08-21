 /*class CartModel{
  late final int? id;
  late final String? productId;
  late final String? productName;
  late final int? initialPrice;
  late final int?  productPrice;
  late final int? quantity;
  late final String? uniTag;
  late final String? image;
}

 {
     "brand" : "KenGen Power",
     "data"  : "12-10-11",
     "status" : false,
     "due" : "1000.00",
     "more" : "pay before day breaks",
     "img" : "images/brand1.png"

    },*/
    class Cart {
    final  int? id;    
    final String? productId;
    final String? productName;
    final  int? initialPrice;
    final int? productPrice;
    final  int? quantity;
    final  bool? unitTag;
    final  String? img; 
 
  
    Cart({
    required this.id,
     required this.productId,
     required this.productName, 
     required  this.initialPrice, 
     required this.productPrice,
     required this.quantity,
     required  this.unitTag, 
     required this.img, 
    });
    
    Cart.fromMap(Map<dynamic,dynamic>res)
    : id = res['id'],
     productId = res ["productId"],
     productName = res ["productName"],
     initialPrice = res ["initialPrice"],
     productPrice = res ["productPrice"],
     quantity = res ["quantity"],
     unitTag = res ["unitTag"],
     img = res ["img"];

 

   Map<String, Object?> toMap(){
   return{
    'id' : id,
    'productId' : productId,
    'productName' : productName,
    'initialPrice' : initialPrice,
    'productPrice' : productPrice,
    'quantity' : quantity,
    'unitTag' : unitTag,
    'image' : img,
   };
}

    }