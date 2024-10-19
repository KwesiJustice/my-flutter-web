import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pos/colors/colors.dart';
import 'package:pos/database/db_helper.dart';
import 'package:pos/features/user_auth/presentation/pages/payment_page.dart';
import 'package:pos/features/user_auth/presentation/widgets/large_buttons.dart';
import 'package:pos/features/user_auth/presentation/widgets/text_size.dart';
import 'package:pos/models/cart_model.dart';
import 'package:pos/provider/cart_provider.dart';
import 'package:provider/provider.dart';
 

class CartScreen extends StatefulWidget {

    const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {

  DBHelper? dbHelper = DBHelper();
  

  @override
  Widget build(BuildContext context) {
  final cart = Provider.of<CartProvider>(context);
    return Scaffold(
       appBar: AppBar(
        title: const Text("My Cart"),
        centerTitle: true,
        actions:   [

          InkWell(
                onTap: (){
                 // Navigator.push(context, MaterialPageRoute(builder: (context) => const InventoryManagementaPage()));
                },),
          
               Center(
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
            "\$${CartProvider.counter}",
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
          
          const SizedBox(width: 20.0)
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
        children: [
          FutureBuilder(
            future:cart.getData(),
            builder: (context, AsyncSnapshot<List<Cart>>snapshot){
            if(snapshot.hasData){
               return Expanded(
                child: ListView.builder(
            itemCount: snapshot.data!.length,
            // ignore: non_constant_identifier_names
            itemBuilder: (CartScreenState, index){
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
                         snapshot.data![index].img.toString(),
                        ),
                ) 
                ), 
                  ),
                 
                
              
                  const SizedBox(width: 10,),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      
                      children: [
                       Text(
                     snapshot.data![index].productName.toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColor.mainColor,
                        fontWeight: FontWeight.w700
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        dbHelper!.delete(snapshot.data![index].id!);
                        cart.removeCounter();
                        cart.removeTotalPrice(double.parse(snapshot.data![index].productPrice.toString()));
                      },
                      child: const Icon(Icons.delete))
                      ],
                    ),
                     
                    const SizedBox(height: 10,),
                    Text(snapshot.data![index].unitTag.toString()  +" "+r"$"+ snapshot.data![index].productPrice.toString() 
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
              
              SizedText(text:  snapshot.data![index].unitTag.toString(),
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
                  Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: (){
                         
                        
                      },
                      child: Container(
                                width: 80,
                                height: 30,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  color:    Colors.green
                                ),
                                child:   Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [     
                                                        InkWell(
                                                        onTap: (){
                                                             int quantity = snapshot.data![index].quantity!;
                                                            int price = snapshot.data![index].initialPrice!;
                                                            quantity--;
                                                            int? newPrice = price * quantity;
                    
                                                            if(quantity > 0){
                                                               dbHelper!.updateQuantity(
                                                              Cart(
                                                                id: snapshot.data![index].id!,
                                                               productId: snapshot.data![index].id!.toString(),
                                                                productName: snapshot.data![index].productName!,
                                                                 initialPrice: snapshot.data![index].initialPrice!,
                                                                  unitTag: snapshot.data![index].unitTag.toString(),
                                                                  productPrice: newPrice,
                                                                   quantity: quantity, 
                                                                    img: snapshot.data![index].img.toString()
                                                                    )
                                                            ).then((value){
                                                               newPrice = 0;
                                                               quantity = 0;
                                                               cart.removeTotalPrice(double.parse(snapshot.data![index].initialPrice!.toString()));
                                                            }).onError((Error, StackTrace){
                                                              print(Error.toString());
                                                            });
                                                            }
                                                           
                                                        },
                                                        child: const Icon(Icons.remove, color: Colors.white,)),
                                                    Text  (snapshot.data![index].quantity.toString(),
                                                      style: const TextStyle(
                                                        fontSize: 16,
                                                        color: Colors.white
                                                        ),),
                                                        InkWell(
                                                          onTap: (){
                                                            int quantity = snapshot.data![index].quantity!;
                                                            int price = snapshot.data![index].initialPrice!;
                                                            quantity++;
                                                            int? newPrice = price * quantity;
                    
                                                            dbHelper!.updateQuantity(
                                                              Cart(
                                                                id: snapshot.data![index].id!,
                                                               productId: snapshot.data![index].id!.toString(),
                                                                productName: snapshot.data![index].productName!,
                                                                 initialPrice: snapshot.data![index].initialPrice!,
                                                                  unitTag: snapshot.data![index].unitTag.toString(),
                                                                  productPrice: newPrice,
                                                                   quantity: quantity, 
                                                                    img: snapshot.data![index].img.toString()
                                                                    )
                                                            ).then((value){
                                                               newPrice = 0;
                                                               quantity = 0;
                                                               cart.addTotalPrice(double.parse(snapshot.data![index].initialPrice!.toString()));
                                                            }).onError((Error, StackTrace){
                                                              print(Error.toString());
                                                            });
                                                          },
                                                          child: const Icon(Icons.add, color: Colors.white,)),
                                        
                                      
                                    ],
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
                    //  Flexible(
                    //   fit: FlexFit.loose,
                    //   child: Container(
              
                    //  )),
                   Text(
                  "\$${snapshot.data![index].productPrice}",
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
            
          ), );
            }
            return const Text(' ');
          }, ),
              Consumer<CartProvider>(builder: (context, value, child){
              return Visibility(
                visible: value.getTotalPrice().toStringAsFixed(2) == "0.00" ? false : true,
                child: Column(
                  children: [
                   ReusableWidget(title: 'Sub Total', value: r'$'+value.getTotalPrice().toStringAsFixed(2),),
                   const ReusableWidget(title: 'Discount 5%', value: r'$''20',),
                   ReusableWidget(title: 'Total', value: r'$'+value.getTotalPrice().toStringAsFixed(2),)
                  ],
                ),
              );
            })
        ],
      ),
        ) ,
    );
  }
}
class ReusableWidget extends StatelessWidget {
  final String title, value;
  const ReusableWidget({super.key, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,style: Theme.of(context).textTheme.headlineMedium,),
          Text(value.toString(), style: Theme.of(context).textTheme.headlineMedium,)
        ],
      ),
    );
  }
}

  checkOutButton()  {
   
    return  Positioned(
      bottom: 20,
      child: AppLargeButton
      (text: "Pay all bills", textColor: Colors.white,onTap: (){Get.to(()=>const PaymentPage());}, )
      ); 
  } 