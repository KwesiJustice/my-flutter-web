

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
    ],
  ),
);
  }
  _mainBackground(){
    return Positioned(
      
      child: Container(
        decoration:  BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              "images/background.JPG"
        ),
      ) ,
      )
  ),
    );
  }
}