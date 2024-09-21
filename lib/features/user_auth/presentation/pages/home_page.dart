

/* import 'package:firebase_auth/firebase_auth.dart'; */
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos/colors/colors.dart';
import 'package:pos/controllers/data_controllers.dart';
import 'package:pos/database/db_helper.dart';
import 'package:pos/features/user_auth/presentation/pages/payment_page.dart';
import 'package:pos/features/user_auth/presentation/widgets/buttons.dart';
// import 'package:pos/features/user_auth/presentation/widgets/buttons.dart';
import 'package:pos/features/user_auth/presentation/widgets/large_buttons.dart';
import 'package:pos/features/user_auth/presentation/widgets/text_size.dart';
import 'package:pos/models/cart_model.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:pos/screens/cart_screen.dart';
import 'package:pos/screens/inventory_screen.dart';
import 'package:provider/provider.dart';
/*  import 'package:pos/global/toast.dart' as badges; */
//import 'package:badges/badges.dart';

 class InventoryManagementaPage extends StatefulWidget {
  const InventoryManagementaPage({super.key});

  @override
  State<InventoryManagementaPage> createState() => _HomePageState();
}

class _HomePageState extends State<InventoryManagementaPage> {
  
  DBHelper? dbHelper = DBHelper();

  final InventoryController _controller = Get.put(InventoryController());

  @override
  Widget build(BuildContext context) {
    if (kDebugMode) {
      print(_controller.list);
    }
    double h = MediaQuery.of(context).size.height;
     double w = MediaQuery.of(context).size.width;

    final cart = Provider.of<CartProvider>(context);
    return Scaffold(

      appBar: AppBar(
        title: const Text("Product List"),
        centerTitle: true,
        actions:   [
          
               InkWell(
                onTap: (){
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const CartScreen()));
                },
                 child: Center(
                   child: Stack(
                     alignment: Alignment.topRight,
                     children: [
                       const Icon(Icons.shopping_bag_outlined, size: 30),
                       Consumer<CartProvider>(
                         builder: (context, CartProvider, child){
                       return Positioned(
                         right: 0,
                         child: Container(
                           padding: const EdgeInsets.all(2),
                           decoration: BoxDecoration(
                             color: Colors.red,
                             borderRadius: BorderRadius.circular(6),
                           ),
                           constraints: const BoxConstraints(
                             minWidth: 14,
                             minHeight: 14,
                           ),
                           
                           child:   Text(
                             '${CartProvider.counter}',
                             style: const TextStyle(
                               color: Colors.white,
                               fontSize: 10,
                             ),
                             textAlign: TextAlign.center,
                           ),
                         ),
                       );
                       },

                       ),
                     ],
                   )
                   
                 ),
               ),
          
          const SizedBox(width: 20.0)
        ],
      ),

        
        backgroundColor: AppColor.backGroundColor,
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
            itemCount: _controller.list.length,
            itemBuilder: (context, index){
            return  Card(
              child: Container(
                margin: const EdgeInsets.only(top: 20, right: 20),
                height: 130,
                width: MediaQuery.of(context).size.width-20,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                     boxShadow: [
                      BoxShadow(
                        color: Color(0xFFd8dbe0),
                        offset: Offset(1, 1),
                        blurRadius: 20.0,
                        spreadRadius: 10,
                      )
                     ]
                ),
                child: Container(
                  margin: const EdgeInsets.only(top: 10, left: 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
              
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 60,
                  width: 60,
                  decoration:     BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      width: 3,
                      color: Colors.grey,
                    ),
                    image:  DecorationImage(
                      fit: BoxFit.cover,
                      image: AssetImage(
                         _controller.list[index]["img"]
                        ),
                ) 
                ), 
                  ),
                 
              
              
                  const SizedBox(width: 10,),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     Text(
                       _controller.list[index]["brand"],
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColor.mainColor,
                        fontWeight: FontWeight.w700
                      ),
                    ),
                     const SizedBox(height: 10,),
                    Text(
                      " ID:846594",
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColor.idColor,
                        fontWeight: FontWeight.w700
                      ),
                    )
                  ],
                               ),
                ),
               
               
              ],
                  ),
              
              SizedText(text:  _controller.list[index]["more"],
               color: AppColor.green),
              const SizedBox(height: 5,)
                ],
              
              ),
              
              Row(
                children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(width: 20,),
                  GestureDetector(
                    onTap: (){
                      _controller.list[index]["status"]=! _controller.list[index]["status"];
                      if (kDebugMode) {
                        print( _controller.list[index]["status"]);
                      }
                       _controller.list.refresh();
                       if (kDebugMode) {
                         print(_controller.newlist.length);
                       }
                    },
                    child: InkWell(
                      onTap: (){
                       dbHelper?.insert( 
                      Cart(
                        id: index,
                         productId: index.toString(),
                          productName:  _controller.list[index]['brand'].toString(), 
                          initialPrice:  _controller.list[index]['due'], 
                          productPrice:  _controller.list[index]['due'], 
                           quantity:  1, 
                            unitTag:  _controller.list[index]['more'].toString(), 
                             img:   _controller.list[index]['img'].toString(), 
                             )
                       ).then((Value){
                        if (kDebugMode) {
                          print('product is added to cart');
                        }
                        cart.addTotalPrice(double.parse(_controller.list[index]['due']));
                      }).onError((Error, StackTrace){
                        if (kDebugMode) {
                          print(Error.toString());
                        }
                      });
                      },
                      child: Container(
                                width: 80,
                                height: 30,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  color:  _controller.list[index]["status"]==false? AppColor.selectBackground:AppColor.green
                                ),
                                child: Center(
                                  child: Text(
                      "Add To cart",
                      style: TextStyle(
                        fontSize: 16,
                        color:  _controller.list[index]["status"]==false? AppColor.selectColor:Colors.white
                      ),
                                  ),
                                ),
                      ),
                    ),
                  ),
                  
                 /* Container(
              width: 8,
              height: 35,
              decoration: BoxDecoration(
                color: AppColor.halfOval,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(30),
                  bottomLeft: Radius.circular(30),
                )
              ),
              
                  ), */
                  
              
                     
                   
                     Container(),
                     Flexible(
                      fit: FlexFit.loose,
                      child: Container(
              
                     )),
                   Text(
                  "\$"+_controller.list[index]["due"],
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColor.mainColor
                  ),
                ),
                const Text(
                  "Due in 3 Days",
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color:  Color(0xFF9ca2ac),
                  ),
                ),
              const SizedBox(
                   height: 9,
              ),
                ]
                  
                
              )
                ],
              )      
                    ],
                  ),
                ),
              ),
            );
           
            },
            
          ),
             /* child: SizedBox(
                  height: h,
                  width: w,
                child:  Stack(
                  children: [
                    _headSection(),
                    Obx((){
                      if(_controller.loading==false){
                        return const Center(
                          child: SizedBox(
                            width: 100,
                            height: 100,
                            child: CircularProgressIndicator()),
                        );
                      }else{
                        return itemlist(cart);
                      }
                    }),
                    checkOutButton(),
                 /*   Row(
                      children: [
                        Text
                      ],
                    ) */
                ],
                ),
                ),*/
            ),
          ],
        ),
        );
  }
  _headSection(){
return SizedBox(
  height: 310,

  child: Stack(
    children: [
_mainBackground(),
curveImage(),
 _buttonContainer(),
 _textContainer(),
    ],
  ),
);
  }
 _buttonContainer(){
    return Positioned(
      right: 58,
      bottom: 10,
      child: GestureDetector(
        onTap: (){
          showModalBottomSheet<dynamic>(
            isScrollControlled:true ,
            barrierColor: Colors.transparent,
            backgroundColor: Colors.transparent,
            context: context, builder: (BuildContext bc){
          return SizedBox(
            height: MediaQuery.of(context).size.height-240,
            child: Stack(
              children: [
                Positioned(
                  bottom: 0,
                  child: Container(
                  color: const Color(0xFFeef1f4).withOpacity(0.7),
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height-300,
                ) ),
                Positioned(
                  top: 0,
                  right: 58,
                  child:  Container(
                    padding: const EdgeInsets.only(top: 5, bottom: 25),
                  width: 60,
                  height: 250,
                  decoration: BoxDecoration(
                    color: AppColor.mainColor,
                    borderRadius: BorderRadius.circular(29)
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppButtons(icon: Icons.cancel,
                      iconColor: AppColor.mainColor, 
                      textColor: Colors.white,
                      background: Colors.white,
                      onTap: (){Navigator.pop(context);},
                      ),
                      AppButtons(icon: Icons.add,
                      iconColor: AppColor.mainColor, 
                      textColor: Colors.white,
                      background: Colors.white,
                      onTap: (){Get.to(()=>const InventoryScreen());},
                      text: "Add Item",
                      ),
                      AppButtons(icon: Icons.history,
                      iconColor: AppColor.mainColor, 
                      textColor: Colors.white,
                      background: Colors.white,
                      onTap: (){Get.to(()=>  const CartScreen());},
                      text: "cartscreen",
                      )
                    ], 
                  ),
                ))
              ],
            ),
          );
          });
        },
        child: Container(
          height: 60,
          width: 60,
         decoration:  BoxDecoration(
          image: const DecorationImage(
            image: AssetImage("images/lines.png")
          ),
          boxShadow: [
            BoxShadow(
              blurRadius: 15,
              offset: const Offset(0, 1),
              color: const Color(0xFF11324d).withOpacity(0.2)
            )
          ]
        ) 
        
            ),
      ));
  } 

  _mainBackground(){
    return Positioned(
      bottom: 12,
      left: 0,
        child: Container(
          height: 300,
          width: MediaQuery.of(context).size.width,
          decoration:    const BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage
              ("images/background.png"),
        ),
        ),
          ),
      );
  }
   
  curveImage(){
    return Positioned(
      left: 0,
      right: -2,
      bottom: 12,
      child: 
    Container(
      height: MediaQuery.of(context).size.height*0.1,
      decoration:    const BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage
              ("images/curve.png"

          ),
        ) 
        ),
    )
    );
  }
 
   itemlist(CartProvider cart){
    return Expanded(
      child: Positioned(
        top: 320, 
        left: 0,
        right: 0,
        bottom: 0,
        child: MediaQuery.removePadding(
          context: context,
         removeTop: true,
      
          child: ListView.builder(
            itemCount: _controller.list.length,
            itemBuilder: (context, index){
            return  Container(
              margin: const EdgeInsets.only(top: 20, right: 20),
              height: 130,
              width: MediaQuery.of(context).size.width-20,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                   boxShadow: [
                    BoxShadow(
                      color: Color(0xFFd8dbe0),
                      offset: Offset(1, 1),
                      blurRadius: 20.0,
                      spreadRadius: 10,
                    )
                   ]
              ),
              child: Container(
                margin: const EdgeInsets.only(top: 10, left: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
            
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 60,
                width: 60,
                decoration:     BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    width: 3,
                    color: Colors.grey,
                  ),
                  image:  DecorationImage(
                    fit: BoxFit.cover,
                    image: AssetImage(
                       _controller.list[index]["img"]
                      ),
              ) 
              ), 
                ),
               
            
            
                const SizedBox(width: 10,),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Text(
                     _controller.list[index]["brand"],
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColor.mainColor,
                      fontWeight: FontWeight.w700
                    ),
                  ),
                   const SizedBox(height: 10,),
                  Text(
                    " ID:846594",
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColor.idColor,
                      fontWeight: FontWeight.w700
                    ),
                  )
                ],
                             ),
              ),
             
             
            ],
                ),
            
            SizedText(text:  _controller.list[index]["more"],
             color: AppColor.green),
            const SizedBox(height: 5,)
              ],
            
            ),
            
            Row(
              children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(width: 20,),
                GestureDetector(
                  onTap: (){
                    _controller.list[index]["status"]=! _controller.list[index]["status"];
                    if (kDebugMode) {
                      print( _controller.list[index]["status"]);
                    }
                     _controller.list.refresh();
                     if (kDebugMode) {
                       print(_controller.newlist.length);
                     }
                  },
                  child: InkWell(
                    onTap: (){
                     dbHelper?.insert( 
                    Cart(
                      id: index,
                       productId: index.toString(),
                        productName:  _controller.list[index]['brand'].toString(), 
                        initialPrice:  _controller.list[index]['due'], 
                        productPrice:  _controller.list[index]['due'], 
                         quantity:  1, 
                          unitTag:  _controller.list[index]['more'].toString(), 
                           img:   _controller.list[index]['img'].toString(), 
                           )
                     ).then((Value){
                      if (kDebugMode) {
                        print('product is added to cart');
                      }
                      cart.addTotalPrice(double.parse(_controller.list[index]['due']));
                    }).onError((Error, StackTrace){
                      if (kDebugMode) {
                        print(Error.toString());
                      }
                    });
                    },
                    child: Container(
                              width: 80,
                              height: 30,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color:  _controller.list[index]["status"]==false? AppColor.selectBackground:AppColor.green
                              ),
                              child: Center(
                                child: Text(
                    "Add To cart",
                    style: TextStyle(
                      fontSize: 16,
                      color:  _controller.list[index]["status"]==false? AppColor.selectColor:Colors.white
                    ),
                                ),
                              ),
                    ),
                  ),
                ),
                
               /* Container(
            width: 8,
            height: 35,
            decoration: BoxDecoration(
              color: AppColor.halfOval,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                bottomLeft: Radius.circular(30),
              )
            ),
            
                ), */
                
            
                   
                 
                   Container(),
                   Flexible(
                    fit: FlexFit.loose,
                    child: Container(
            
                   )),
                 Text(
                "\$"+_controller.list[index]["due"],
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColor.mainColor
                ),
              ),
              const Text(
                "Due in 3 Days",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color:  Color(0xFF9ca2ac),
                ),
              ),
            const SizedBox(
                 height: 9,
            ),
              ]
                
              
            )
              ],
            )      
                  ],
                ),
              ),
            );
           
            },
            
          ),
           
      )),
        
   );
    
    
  }
  
  checkOutButton()  {
   
    return  Positioned(
      bottom: 20,
      child: AppLargeButton
      (text: "Pay all bills", textColor: Colors.white,onTap: (){Get.to(()=>const PaymentPage());}, )
      ); 
  } 
  _textContainer(){
    return const Stack(
      children: [
        Positioned(
                left: 0,
                top: 100,
                child: Text( 
                "My Bills",
                style: TextStyle(
                  fontSize: 70, 
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF293952),
                ),
              )),
              Positioned(
                top: 40,
                left: 80,
                child: Text( 
                "My Bills",
                style: TextStyle(
                  fontSize: 50, 
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              )),
      ],
    );
  }
  
}
 
  