import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/View/Screens/authModule/LoginScreen/loginScreen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:page_transition/page_transition.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(color: Colors.black),
            child: Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(),
              child: Image.asset("assets/images/Background Image.png", fit: BoxFit.fill),
            ),
          ),

          Positioned(
            child: Container(
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                // backgroundBlendMode: BlendMode.darken,
                // gradient: LinearGradient(
                //
                //     colors: [Color(0xff000000).withOpacity(0.70),Color(0xff2D2E4A).withOpacity(0.6)],
                //     begin: Alignment.topCenter,
                //     end: Alignment.bottomCenter
                // ),
                // color: Colors.transparent.withOpacity(0.1)
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Stack(
                        children: [
                          SvgPicture.asset("assets/images/Subtract (2).svg", width: MediaQuery.of(context).size.width),
                          Positioned(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(height: 40),

                                  Text(
                                    "Shop Smart, Shop Stylish: Your Ultimate E-Commerce Companion!",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 25, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: Color(0xFFFFFFFF)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      Positioned.fill(
                        bottom: -31,

                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: GestureDetector(
                            onTap: () async {
                              // Mark first launch as complete
                              final prefs = await SharedPreferences.getInstance();
                              await prefs.setBool('firstLaunch', false);
                              
                              // Navigate to login
                              Get.offAll(() => const LoginScreen(), transition: Transition.fadeIn);
                            },
                            child: Container(
                              height: 87,
                              width: 87,
                              decoration: BoxDecoration(color: primaryColor.value, shape: BoxShape.circle),
                              child: Icon(CupertinoIcons.arrow_right, color: Colors.white, size: 28),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 55),

                  // GestureDetector(
                  //     onTap: (){
                  //       // Navigator.pop(context);
                  //       Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>LoginScreen()));
                  //     },
                  //     child: Image.asset("assets/images/Group 1.png"))
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
