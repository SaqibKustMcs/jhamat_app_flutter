import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import '../../Constants/colors.dart';
import '../../Controller/appControllers.dart';

class InputFields extends StatelessWidget {
  final appController = Get.find<AppController>();
  String headerText;
  String hintText;
  bool hasHeader;
  TextEditingController? textController;
  bool? isEditable = true;
  Widget? suffixIcon;
  void Function(dynamic)? onChange;
  TextInputType? inputType;
  Widget? prefixIcon;

  InputFields({
    Key? key,
    this.prefixIcon,
    required this.headerText,
    required this.hintText,
    required this.hasHeader,
    this.textController,
    this.isEditable,
    this.suffixIcon,
    this.inputType,
    required this.onChange,
  }) : super(key: key);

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
          keyboardType: inputType ?? TextInputType.text,
          inputFormatters: [
            inputType == null ? LengthLimitingTextInputFormatter(headerText.contains('Name') ? 18 : 50) : FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,10}')),
          ],
          onChanged: (val) {
            onChange?.call(val);
          },
          style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 1, fontSize: 16, fontFamily: 'Nunito Sans', color: textHeadingColor.value),
          decoration: InputDecoration(
            suffixIcon: suffixIcon ?? suffixIcon,
            focusColor: hintColor.value,

            labelStyle: TextStyle(letterSpacing: 0.1, fontWeight: FontWeight.w600, fontSize: 16, fontFamily: 'Nunito Sans', color: textHeadingColor.value),
            prefixIcon: prefixIcon ?? prefixIcon,
            // prefixIcon: prefixIcon,
            contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
            hintStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, fontFamily: 'Nunito Sans', color: grey2.value),
            filled: true,
            fillColor: inputFieldBackgroundColor.value,
            hintText: hintText,

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: hintColor.value, width: 1),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: hintColor.value, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: hintColor.value, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: primaryColor.value, width: 1),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ],
    );
  }
}

class InputFieldPassword extends StatefulWidget {
  String headerText;
  String hintText;
  TextEditingController? textController;
  bool? isEditable = true;
  void Function(dynamic) onChange;
  String? svg;
  Widget? prefixIcon;

  InputFieldPassword({Key? key, required this.headerText, required this.hintText, required this.textController, required this.onChange, this.isEditable, this.prefixIcon, this.svg})
    : super(key: key);

  @override
  State<InputFieldPassword> createState() => _InputFieldPasswordState();
}

class _InputFieldPasswordState extends State<InputFieldPassword> {
  bool _visible = true;
  final appController = Get.find<AppController>();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 0),
          child: TextField(
            cursorColor: primaryColor.value,
            cursorHeight: 20,
            textInputAction: TextInputAction.next,
            enabled: widget.isEditable,
            onChanged: (val) {
              widget.onChange(val);
            },
            style: TextStyle(letterSpacing: 1.44, fontSize: 16, fontWeight: FontWeight.w600, color: textHeadingColor.value, fontFamily: 'Nunito Sans'),
            controller: widget.textController,
            obscureText: _visible,
            decoration: InputDecoration(
              prefixIcon: Container(height: 20, padding: EdgeInsets.all(15), child: widget.prefixIcon),
              labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, fontFamily: 'Nunito Sans', color: textHeadingColor.value),
              contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              hintText: widget.hintText,
              hintStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 16, fontFamily: 'Nunito Sans', color: grey2.value),
              filled: true,
              //<-- SEE HERE
              fillColor: inputFieldBackgroundColor.value,

              //focusColor: activeInputColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: hintColor.value, width: 1),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: hintColor.value, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: hintColor.value, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: primaryColor.value, width: 1),
                borderRadius: BorderRadius.circular(16),
              ),
              suffixIcon: IconButton(
                icon: Icon(_visible ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: primaryColor.value),
                onPressed: () {
                  setState(() {
                    _visible = !_visible;
                  });
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

TextStyle defaultBtnStyle = new TextStyle(color: btnTxtColor.value, fontSize: 18, fontFamily: 'sfpro');

class InputFieldsWithSeparateIcon extends StatelessWidget {
  final appController = Get.find<AppController>();
  String headerText;
  String hintText;
  bool hasHeader;
  TextEditingController? textController;
  bool? isEditable = true;
  Widget? suffixIcon;
  void Function(dynamic)? onChange;
  String? svg;
  TextInputType? inputType;

  InputFieldsWithSeparateIcon({
    Key? key,
    required this.headerText,
    required this.hintText,
    required this.hasHeader,
    this.textController,
    this.isEditable,
    this.suffixIcon,
    this.svg,
    this.inputType,
    required this.onChange,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: Text(
            headerText,
            style: TextStyle(color: headingColor.value, fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'Nunito Sans'),
          ),
        ),
        Container(
          width: Get.width * 0.95,
          child: Row(
            children: [
              Container(
                width: 60,
                height: 58,
                decoration: BoxDecoration(
                  color: inputFieldBackgroundColor.value,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(8), bottomLeft: Radius.circular(8)),
                ),
                child: Center(child: SvgPicture.asset('assets/svgs/$svg.svg', color: headingColor.value)),
              ),
              SizedBox(width: 4),
              Expanded(
                child: TextField(
                  cursorColor: primaryColor.value,
                  cursorHeight: 20,
                  controller: textController,
                  enabled: isEditable,
                  keyboardType: inputType ?? TextInputType.text,
                  inputFormatters: [LengthLimitingTextInputFormatter(headerText.contains('Name') ? 12 : 40)],
                  style: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: inputFieldTextColor.value),
                  decoration: InputDecoration(
                    hintStyle: TextStyle(fontSize: 14, fontFamily: 'Nunito Sans', color: hintColor.value),
                    filled: true,
                    fillColor: inputFieldBackgroundColor.value,
                    hintText: hintText,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
                      borderSide: BorderSide(color: cardColor.value, width: 0.1),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
                      borderSide: BorderSide(color: cardColor.value, width: 0.1),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
                      borderSide: BorderSide(color: cardColor.value, width: 0.1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: cardColor.value, width: 0.1),
                      borderRadius: BorderRadius.only(topRight: Radius.circular(8), bottomRight: Radius.circular(8)),
                    ),
                    suffixIcon: suffixIcon != null ? suffixIcon : SizedBox(),
                  ),
                  onChanged: (value) {
                    onChange?.call(value);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

RegExp lowerCase = new RegExp(r"(?=.*[a-z])\w+");
RegExp upperCase = new RegExp(r"(?=.*[A-Z])\w+");
RegExp containsNumber = new RegExp(r"(?=.*?[0-9])");
RegExp hasSpecialCharacters = new RegExp(
  r"[ !@#$%^&*()_+\-=\[\]{};':"
  "\\|,.<>\/?]",
);
