

/* import 'package:firebase_auth/firebase_auth.dart'; */
import 'package:flutter/material.dart';
import 'package:pos/colors/colors.dart';
import 'package:pos/features/user_auth/presentation/widgets/text_size.dart';
/*  import 'package:pos/global/toast.dart'; */


 class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    double h = MediaQuery.of(context).size.height;
     double w = MediaQuery.of(context).size.width;
    return Scaffold(
        backgroundColor: AppColor.backGroundColor,
        body: SizedBox(
          height: h,
          width: w,
        child:  Stack(
          children: [
            _headSection(),
            _listBills(),
        ],
        ),
        ),
    );
  }
  _headSection(){
return SizedBox(
  height: 310,

  child: Stack(
    children: [
_mainBackground(),
_curveImageContainer(),
 _buttonContainer(),
    ],
  ),
);
  }
  _mainBackground(){
    return Positioned(
      bottom: 10,
      left: 0,
        child: Container(
          height: 300,
          width: MediaQuery.of(context).size.width,
          decoration:    const BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage
              ("images/background.png"),
        ) 
        ),
          ),
      );
  }
  _curveImageContainer(){
    return Positioned(
      left: 0,
      right: -2,
      bottom: 10,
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
  _buttonContainer(){
    return Positioned(
      right: 58,
      bottom: 14,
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

    ));
  }
  _listBills(){
    return Positioned(
      top: 320,
      child: Container(
        height: 130,
        width: MediaQuery.of(context).size.width-20,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            bottomLeft: Radius.circular(30),
          ),
             boxShadow: [
              BoxShadow(
                color: Color(0xFFd8dbe0),
                offset: Offset(0, 1),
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
            image: const DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage
              ("images/brand1.png"),
        ) 
        ), 
          ),
          Flexible(
            fit:FlexFit.loose, child:  Container()),
          const Text(
          "\$1248.00",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppColor.mainColor
          ),
        ),
        const Text(
          "Due in 3 days",
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color:  Color(0xFF9ca2ac),
          ),
        ),
      const SizedBox(
     height: 10,
      ),
        
          const SizedBox(width: 10,),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "KenGen Power",
            style: TextStyle(
              fontSize: 16,
              color: AppColor.mainColor,
              fontWeight: FontWeight.w700
            ),
          ),
          const SizedBox(
            height: 10,
          ),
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
       
      ],
    ),
SizedText(text: "Auto pay on 12th July 2", color: AppColor.green),
const SizedBox(height: 5,)
  ],

),
Row(
  children: [
Column(
  children: [
    const SizedBox(width: 5,),
    Container(
      width: 80,
      height: 30,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        color: AppColor.selectBackground
      ),
      child: Center(
        child: Text(
          "Select",
          style: TextStyle(
            fontSize: 16,
            color: AppColor.selectColor
          ),
        ),
      ),
    ),
    Container(
      width: 5,
      height: 35,
      decoration: BoxDecoration(
        color: AppColor.halfOval,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          bottomLeft: Radius.circular(30),
        )
      ),
    )
  ],
    
  
)
  ],
)      
            ],
          ),
        ),
      ));
  }
}
