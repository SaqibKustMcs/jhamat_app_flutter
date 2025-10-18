import 'package:cloth_shop_flutter/Controller/appControllers.dart';
import 'package:cloth_shop_flutter/View/Screens/UpdatePasswordSuccess/updatePasswordSuccess.dart';
import 'package:cloth_shop_flutter/View/Widgets/commonWidgets.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:cloth_shop_flutter/View/Widgets/inputFields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class UpdatePassword extends StatefulWidget {
  const UpdatePassword({super.key});

  @override
  State<UpdatePassword> createState() => _UpdatePasswordState();
}

class _UpdatePasswordState extends State<UpdatePassword> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  AppController appController = Get.find<AppController>();

  bool _isVisible = false;
  var checkBoxValue = false;
  TextEditingController _pwdC = TextEditingController();
  TextEditingController _pwdC2 = TextEditingController();
  var nameError = ''.obs;
  var colorError = ''.obs;
  var passErr = ''.obs;
  var passErr2 = ''.obs;
  var isChecked = false.obs;
  var emailErr = ''.obs;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: 200));

    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _isVisible = !_isVisible;
        });
      }
    });
  }

  @override
  void dispose() {
    // TODO: implement d
    super.dispose();
    _controller.dispose();
    _pwdC2.dispose();
    _pwdC.dispose();
  }

  void _animateText() {
    if (!_controller.isAnimating) {
      // _controller.reset();
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        // backgroundColor: primaryBackgroundColor.value,
        body: Container(
          height: MediaQuery.of(context).size.height,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(color: Color(0xffFFFFFF)),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      height: 320,
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.zero,

                      child: SvgPicture.asset("assets/images/Group 14.svg", fit: BoxFit.fill, height: 320, width: MediaQuery.of(context).size.width),
                    ),
                    Positioned(
                      top: 50,
                      left: 20,
                      child: InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(color: Color(0xffFFFFFF).withOpacity(0.30), shape: BoxShape.circle),
                          child: Icon(Icons.arrow_back, color: Color(0xffFFFFFF)),
                        ),
                      ),
                    ),
                  ],
                ),
                appController.isVisible == true ? SizedBox(height: 30) : SizedBox(height: 30),
                Column(
                  children: [
                    Text(
                      "Update Password",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 25, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Color(0xFF2D2E4A)),
                    ),
                    SizedBox(height: 56),

                    InputFieldPassword(
                      textController: _pwdC,
                      hintText: "Enter new password",
                      prefixIcon: SvgPicture.asset("assets/images/Group 3.svg"),
                      headerText: "",
                      onChange: (val) {
                        if (passErr.value != '') {
                          passErr.value = '';
                        }
                      },
                      isEditable: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Row(
                        children: [_isVisible == true ? FadeTransition(opacity: _animation, child: CommonWidgets.showErrorMessage(passErr.value)) : SizedBox(height: 21)],
                      ),
                    ),
                    InputFieldPassword(
                      textController: _pwdC2,
                      hintText: "Confirm new password",
                      prefixIcon: SvgPicture.asset("assets/images/Group 3.svg"),
                      headerText: "",
                      onChange: (val) {
                        if (passErr2.value != '') {
                          passErr2.value = '';
                        }
                      },
                      isEditable: true,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: Row(
                        children: [_isVisible == true ? FadeTransition(opacity: _animation, child: CommonWidgets.showErrorMessage(passErr2.value)) : SizedBox(height: 22)],
                      ),
                    ),

                    SizedBox(height: 67),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: CustomButton(
                        title: "Update Now",
                        onTap: () {
                          print("${_pwdC.text}    ${_pwdC2.text}");
                          _verifyFields();

                          _animateText();
                        },
                      ),
                    ),
                    SizedBox(height: 14),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _verifyFields() async {
    if (_pwdC.text.trim() == '') {
      print(passErr.value);
      passErr.value = 'Please enter your password';
    } else if (_pwdC.text.length < 8) {
      passErr.value = 'Minimum length should be 8';
    } else if (!lowerCase.hasMatch(_pwdC.text)) {
      passErr.value = 'Minimum 1 lowercase character required';
    } else if (!upperCase.hasMatch(_pwdC.text)) {
      passErr.value = 'Minimum 1 uppercase character required';
    } else if (!containsNumber.hasMatch(_pwdC.text)) {
      passErr.value = 'Minimum 1 digit required';
    } else if (!hasSpecialCharacters.hasMatch(_pwdC.text)) {
      passErr.value = 'Minimum 1 special character required';
    } else if (_pwdC2.text.trim() == '') {
      passErr2.value = 'Please confirm your password';
    } else if (_pwdC.text != _pwdC2.text) {
      // passErr2.value = 'Minimum 1 special character required';
      passErr2.value = 'Password should be same';
      // Fluttertoast.showToast(msg: "Password should be same",backgroundColor: primaryColor.value);
    } else {
      FocusManager.instance.primaryFocus?.unfocus();
      Get.to(() => UpdatePasswordSuccess(), transition: Transition.rightToLeftWithFade);
      // Navigator.push(context, MaterialPageRoute(builder: (context)=>UpdatePasswordSuccess()));
    }
  }
}
