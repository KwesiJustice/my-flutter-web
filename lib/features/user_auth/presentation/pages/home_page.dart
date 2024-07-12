

/* import 'package:firebase_auth/firebase_auth.dart'; */
import 'package:flutter/material.dart';
import 'package:pos/colors/colors.dart';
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
        backgroundColor: Appcolor.backGroundColor,
        body: SizedBox(
          height: h,
        child:  Stack(
          children: [
            _headSection(),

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
      
        child: Container(
          decoration:    const BoxDecoration(
            image: DecorationImage(
              fit: BoxFit.cover,
              image: AssetImage
              ("images/background.png"

          ),
        ) 
        ),
          ),
      );
  }
  _curveImageContainer(){
    return Positioned(
      left: 0,
      right: -2,
      bottom: 0,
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
    return Positioned(child: 
    Container(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            blurRadius: 500,
            offset: Offset(0, 1),
            color: Color.fromARGB(255, 78, 96, 105)
          )
        ]
      )

    ));
  }
}
