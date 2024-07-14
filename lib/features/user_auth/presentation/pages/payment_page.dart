import 'package:flutter/material.dart';
import 'package:pos/colors/colors.dart';

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  @override
  Widget build(BuildContext context) {
      double h = MediaQuery.of(context).size.height;
     double w = MediaQuery.of(context).size.width;
    return  Scaffold(
      body: Container(
        padding: const EdgeInsets.only(top: 80, left: 20, right: 20),
          height: h,
          width: w,

          decoration:    const BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage
              ("images/paymentbackground.png"),
        ),
        ),
        child: Column(
          children: [

            Container(
              width: double.maxFinite,
              height: h*0.14,
               decoration:    const BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.fitWidth,
              image: AssetImage
              ("images/success.png"),
        ),
        ),
            ),
            const Text( 
                "Success !",
                style: TextStyle(
                  fontSize: 30, 
                  fontWeight: FontWeight.bold,
                  color: AppColor.mainColor,
                ),
              ),
                Text( 
                "Payment is completed for 2 bills",
                style: TextStyle(
                  fontSize: 20, 
                  fontWeight: FontWeight.w600,
                  color: AppColor.idColor,
                ),
              ), 
              SizedBox(height: h*0.045,),
              Container(
                height: 160,
                width: 350,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    width: 2,
                    color: Colors.grey.withOpacity(0.5),
                  )
                ),
                  child: Container(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(25),
                                color: Colors.green,
                              ),
                              child: const Icon(Icons.done, size: 30, color: Colors.white,),
                            ),

                          ],
                        )
                      ],
                    ),
                  ),
              ),
              
          ],
        ),
          ),

    );
  }
}