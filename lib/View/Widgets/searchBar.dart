import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../Constants/colors.dart';
import '../../Controller/appControllers.dart';

class SearchBarField extends StatelessWidget {
  final appController = Get.find<AppController>();
  String headerText;
  String hintText;
  bool hasHeader;
  TextEditingController? textController;
  bool? isEditable = true;
  Widget? suffixIcon;
  Function? onChange;
  TextInputType? inputType;
  Widget? prefixIcon;

  SearchBarField(
      {Key? key,
        this.prefixIcon,
        required this.headerText,
        required this.hintText,
        required this.hasHeader,
        this.textController,
        this.isEditable,
        this.suffixIcon, this.inputType,
        required this.onChange})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Container(
        //   margin: const EdgeInsets.only(
        //     bottom: 10,
        //   ),
        //   child: Text(
        //     headerText,
        //     style: TextStyle(
        //       color: placeholderColor,
        //       fontSize: 14,
        //       fontWeight: FontWeight.w500,
        //       fontFamily: 'sfpro',
        //     ),
        //   ),
        // ),
        TextField(

          textInputAction: TextInputAction.next,


          cursorColor: primaryColor.value,
          cursorHeight: 20,

          controller: textController,
          enabled: isEditable,
          keyboardType: inputType?? TextInputType.text,
          inputFormatters: [
            inputType == null ?
            LengthLimitingTextInputFormatter(headerText.contains('Name') ? 18 : 50):
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,10}'))
          ],
          style: TextStyle(
              fontWeight: FontWeight.w600,
              letterSpacing: 1,

              fontSize: 16,
              fontFamily: 'Nunito Sans',
              color: textHeadingColor.value),
          decoration: InputDecoration(
            focusColor: hintColor.value,

            labelStyle: TextStyle(
                letterSpacing: 0.1,
                fontWeight: FontWeight.w600,
                fontSize: 16,
                fontFamily: 'Nunito Sans',
                color: textHeadingColor.value),


             prefixIcon:prefixIcon??prefixIcon,
            // prefixIcon: prefixIcon,
            contentPadding: EdgeInsets.symmetric(vertical: 10,horizontal: 20),
            hintStyle: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                fontFamily: 'Nunito Sans',
                color:grey2.value),
            // filled: true,
            // fillColor: inputFieldBackgroundColor.value,
            hintText: hintText,

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),

              borderSide: BorderSide(color: hintColor.value, width: 1),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color:hintColor.value, width: 1),
            ),
            enabledBorder: OutlineInputBorder(

              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color:lightGrey.value, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                  color: primaryColor.value, width: 1),
              borderRadius: BorderRadius.circular(16),
            ),
            suffixIcon:Container(

                child: suffixIcon),

          ),)
      ],
    );}
}