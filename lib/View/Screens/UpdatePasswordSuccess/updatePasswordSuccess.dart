import 'package:cloth_shop_flutter/View/Screens/authModule/LoginScreen/loginScreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../../Widgets/customButton/custombutton.dart';
class UpdatePasswordSuccess extends StatelessWidget {
  const UpdatePasswordSuccess({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        color: Color(0xffFFFFFF),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                    height: 320,
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.zero,

                    child: SvgPicture.asset("assets/images/Group 14.svg",fit: BoxFit.fill,height: 320,width:MediaQuery.of(context).size.width ,)),                Positioned(
                    top: 50,
                    left: 20,
                    child: InkWell(
                      onTap: (){
                        Navigator.pop(context);
                      },
                      child: Container(height: 40,width: 40,decoration: BoxDecoration(
                          color: Color(0xffFFFFFF).withOpacity(0.30),
                          shape: BoxShape.circle

                      ),
                        child: Icon(
                          Icons.arrow_back,
                          color: Color(0xffFFFFFF),
                        ),

                      ),
                    )),
              ],
            ),
            SizedBox(height: 30,),
            Text(
                "Password Updated",
                textAlign : TextAlign.center,
                style :TextStyle(
                  fontSize : 25,
                  fontFamily: "Nunito Sans",

                  fontWeight  :FontWeight.w600,
                  color :Color(0xFF2D2E4A),

                )
            ),
            SizedBox(height: 24,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22.0),
              child: Text(
                'Your password has been updated successfully.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize : 16,
                  fontFamily: "Nunito Sans",

                  fontWeight  :FontWeight.w400,
                  color :Color(0xFF2D2E4A),),),
            ),
            SizedBox(height: 24,),
            SvgPicture.asset("assets/images/Shield2.svg"),
            SizedBox(height: 24,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: CustomButton(title: "Continue",onTap: (){
                print(("saqib"));

                Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context)=>LoginScreen()), (route) => false);
              }),
            ),

          ],
        ),
      ),
    );
  }
}
