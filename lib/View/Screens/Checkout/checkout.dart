import 'package:cloth_shop_flutter/Controller/appControllers.dart';
import 'package:cloth_shop_flutter/View/Screens/PaymentConfirmScreen/paymentConfirmScreen.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../Constants/colors.dart';
import '../../Widgets/commonWidgets.dart';
import '../../Widgets/customButton/custombutton.dart';
import '../../Widgets/inputFields.dart';
import '../../Widgets/searchBar.dart';

class Checkout extends StatefulWidget {
  const Checkout({super.key});

  @override
  State<Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<Checkout> with SingleTickerProviderStateMixin {
  List paymentMethod = [
    {"image": "assets/images/p1.png", "title": "Pay in cash", "subTitle": "Cash on delivery"},
    {"image": "assets/images/p2.png", "title": "Paypal", "subTitle": "Add paypal account"},
    {"image": "assets/images/p3.png", "title": "Apple Pay", "subTitle": "Add Apple Pay account"},
    {"image": "assets/images/p4.png", "title": "G Pay", "subTitle": "Add G-Pay account"},
    {"image": "assets/images/p5.png", "title": "Master / Visa Card", "subTitle": "1234 **** **** ***0"},
    {"image": "assets/images/p6.png", "title": "Blockchain", "subTitle": "Add / Connect Wallet"},
  ];
  List coinList = [
    {"image": "assets/images/cThether.png", "title": "Thether", "subTitle": "USDT"},
    {"image": "assets/images/usdCoin.png", "title": "USD Coin", "subTitle": "USDT"},
    {"image": "assets/images/binance.png", "title": "Binance USD", "subTitle": "BUSD"},
    {"image": "assets/images/bnb.png", "title": "BNB", "subTitle": "BNB"},
    {"image": "assets/images/theream.png", "title": "Ethereum", "subTitle": "Add paypal account"},
    {"image": "assets/images/bitcoin.png", "title": "BitCoin", "subTitle": "BTC"},
    {"image": "assets/images/tron.png", "title": "TRON", "subTitle": "TRX"},
    {"image": "assets/images/avalanche.png", "title": "Avalanche", "subTitle": "AVAX"},
  ];
  bool confirmShippingAddessCheck = true;

  AppController appController = AppController();

  late AnimationController _controller;
  late Animation<double> _animation;
  bool _isVisible = false;
  bool standardShipping = true;
  bool expressShipping = false;

  TextEditingController _nameC = TextEditingController();
  TextEditingController _emailC = TextEditingController();
  var nameError = ''.obs;
  var emailErr = ''.obs;
  void initState() {
    // TODO: implement initState
    super.initState();
    appController.selectedIndexTabs.value = 0;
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

  void dispose() {
    // TODO: implement d
    super.dispose();

    _controller.dispose();
    _nameC..dispose();
    _emailC.dispose();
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
        body: SafeArea(
          child: Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Column(
              children: [
                SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                          child: Icon(Icons.arrow_back, color: grey3.value),
                        ),
                      ),
                      Text(
                        "Check Out",
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                      SizedBox(width: 40),
                    ],
                  ),
                ),
                SizedBox(height: 24),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        child: Container(
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  appController.selectedIndexTabs.value > 0
                                      ? Container(
                                          height: 16,
                                          width: 16,
                                          decoration: BoxDecoration(color: darkGrey.value, shape: BoxShape.circle),
                                          child: Center(child: Icon(Icons.check, color: background.value, size: 10)),
                                        )
                                      : Container(
                                          height: 16,
                                          width: 16,
                                          decoration: BoxDecoration(color: primaryColor.value, shape: BoxShape.circle),
                                          child: Center(
                                            child: Text(
                                              "1",
                                              textAlign: TextAlign.start,

                                              style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
                                            ),
                                          ),
                                        ),
                                  SizedBox(width: 8),
                                  Text(
                                    "Shipping",
                                    textAlign: TextAlign.start,

                                    style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              appController.selectedIndexTabs.value == 0
                                  ? Container(height: 2, width: 85, decoration: BoxDecoration(color: primaryColor.value))
                                  : SizedBox(height: 0, width: 0),
                            ],
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () {},
                        child: Container(
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  appController.selectedIndexTabs.value > 1
                                      ? Container(
                                          height: 16,
                                          width: 16,
                                          decoration: BoxDecoration(color: darkGrey.value, shape: BoxShape.circle),
                                          child: Center(child: Icon(Icons.check, color: background.value, size: 10)),
                                        )
                                      : Container(
                                          height: 16,
                                          width: 16,
                                          decoration: BoxDecoration(color: primaryColor.value, shape: BoxShape.circle),
                                          child: Center(
                                            child: Text(
                                              "2",
                                              textAlign: TextAlign.start,

                                              style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
                                            ),
                                          ),
                                        ),
                                  SizedBox(width: 8),
                                  Text(
                                    "Payment",
                                    textAlign: TextAlign.start,

                                    style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              appController.selectedIndexTabs.value == 1
                                  ? Container(height: 2, width: 85, decoration: BoxDecoration(color: primaryColor.value))
                                  : SizedBox(height: 0, width: 0),
                            ],
                          ),
                        ),
                      ),
                      InkWell(
                        child: Container(
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    height: 16,
                                    width: 16,
                                    decoration: BoxDecoration(color: primaryColor.value, shape: BoxShape.circle),
                                    child: Center(
                                      child: Text(
                                        "3",
                                        textAlign: TextAlign.start,

                                        style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "Review",
                                    textAlign: TextAlign.start,

                                    style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              appController.selectedIndexTabs.value == 2
                                  ? Container(height: 2, width: 85, decoration: BoxDecoration(color: primaryColor.value))
                                  : SizedBox(height: 0, width: 0),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),

                Visibility(
                  visible: appController.selectedIndexTabs.value == 0 ? true : false,
                  child: Expanded(child: shipping()),
                ),
                Visibility(
                  visible: appController.paymentmethod.value == true && appController.selectedIndexTabs.value == 1 ? true : false,
                  child: Expanded(child: Container(child: payment())),
                ),
                Visibility(
                  visible: appController.cryptolist.value == true && appController.selectedIndexTabs.value == 1 ? true : false,
                  child: Expanded(
                    child: Container(
                      child: Expanded(child: Container(child: paymentwithCryptoList())),
                    ),
                  ),
                ),

                Visibility(
                  visible: appController.scanPay.value == true && appController.selectedIndexTabs.value == 1 ? true : false,
                  child: Expanded(
                    child: Container(
                      child: Expanded(child: Container(child: qrWidget())),
                    ),
                  ),
                ),
                Visibility(
                  visible: appController.isPayWithCard.value == true && appController.selectedIndexTabs.value == 1 ? true : false,
                  child: Expanded(
                    child: Container(
                      child: Expanded(child: Container(child: paymentWithCard())),
                    ),
                  ),
                ),

                Visibility(
                  visible: appController.selectedIndexTabs.value == 2 ? true : false,
                  child: Expanded(child: Container(child: review())),
                ),

                // Expanded(child: Container(child: review())),

                // Expanded(child: Container(child: paymentWithCard())),
                // Expanded(child: Container(child: qrWidget())),

                // Expanded(child: Container(child: paymentwithCryptoList())),

                // Expanded(child: Container(child: payment())),
                // Expanded(child: shipping()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget review() {
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SizedBox(height: 24),

                Row(
                  children: [
                    Flexible(
                      child: Text(
                        "Please confirm & submit your order",
                        textAlign: TextAlign.start,

                        style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                Row(
                  children: [
                    Flexible(
                      child: Text(
                        "By clicking submit order, you agree to the Terms & Conditions and Privacy Policy.",
                        textAlign: TextAlign.start,

                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                Container(
                  height: 112,
                  width: MediaQuery.of(context).size.width,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(width: 1, color: lightGrey.value),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Payment",
                            textAlign: TextAlign.start,

                            style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                          Text(
                            "Edit",
                            textAlign: TextAlign.start,

                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                          ),
                        ],
                      ),
                      appController.payWithCash.value == false
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(height: 16, width: 25.8, child: Image.asset("assets/images/masterCard.png")),
                                    SizedBox(width: 12),
                                    Text(
                                      "89** **** **** 1234",
                                      textAlign: TextAlign.start,

                                      style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                    ),
                                  ],
                                ),
                                Text(
                                  "15/6",
                                  textAlign: TextAlign.start,

                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(height: 24, width: 25.8, child: Image.asset("assets/images/p1.png")),
                                    SizedBox(width: 12),
                                    Text(
                                      "Cash on delivery",
                                      textAlign: TextAlign.start,

                                      style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                    ),
                                  ],
                                ),
                                Icon(Icons.check, color: primaryColor.value, size: 20),
                              ],
                            ),
                    ],
                  ),
                ),
                SizedBox(height: 24),
                Container(
                  width: MediaQuery.of(context).size.width,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
                    border: Border.all(width: 1, color: lightGrey.value),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Shipping Address",
                            textAlign: TextAlign.start,

                            style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                          Text(
                            "Edit",
                            textAlign: TextAlign.start,

                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                          ),
                        ],
                      ),
                      SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Name",
                            textAlign: TextAlign.start,

                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "James Albert",
                            textAlign: TextAlign.start,

                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Email",
                            textAlign: TextAlign.start,

                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "jamesalb@email.com",
                            textAlign: TextAlign.start,

                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Phone",
                            textAlign: TextAlign.start,

                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "+44 912-8397283",
                            textAlign: TextAlign.start,

                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.only(bottom: 40, right: 23, left: 23, top: 24),
            decoration: BoxDecoration(
              color: Color(0xffFFFFFF),
              boxShadow: [
                BoxShadow(
                  // color: Colors.black26,
                  color: Color(0xff000000).withOpacity(0.1),
                  spreadRadius: 0,
                  blurRadius: 20.0,
                  offset: Offset(0, -4),
                ),
              ],
              borderRadius: BorderRadius.only(topRight: Radius.circular(24), topLeft: Radius.circular(24)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Order summary",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Container(
                  width: MediaQuery.of(context).size.width,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(width: 1, color: lightGrey.value),
                  ),

                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Amount",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "\$ 459.39",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Delivery Fee",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "\$ 10.00",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Discount",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "\$ 46.50",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                          ),
                        ],
                      ),
                      SizedBox(height: 24),
                      DottedLine(dashColor: grey2.value),

                      SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total Amount",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Text(
                            "\$ 422.89",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24),

                CustomButton(
                  onTap: () {
                    appController.payWithCash.value == true
                        ? Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentConfirmScreen()))
                        : CommonWidgets().paymentSuccessBottomSheet(context);
                  },
                  title: "Submit Order",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget paymentWithCard() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        child: Column(
          children: [
            SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  "Add your card details",
                  textAlign: TextAlign.start,

                  style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                ),
              ],
            ),
            SizedBox(height: 24),
            Container(
              height: 210,
              width: MediaQuery.of(context).size.width,
              clipBehavior: Clip.hardEdge,
              padding: EdgeInsets.zero,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: lightGrey.value),
              child: Stack(
                children: [
                  Container(
                    height: 210,
                    width: MediaQuery.of(context).size.width,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [Container(width: 135, child: Image.asset("assets/images/paymentcardbg.png"))],
                    ),
                  ),
                  Positioned(
                    child: Container(
                      height: 210,
                      width: MediaQuery.of(context).size.width,
                      padding: EdgeInsets.all(24),

                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(children: [Container(width: 38.77, height: 24, child: Image.asset("assets/images/masterCard.png"))]),
                          Column(
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "Card number",
                                    textAlign: TextAlign.start,

                                    style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10),
                              Row(
                                children: [
                                  Text(
                                    "1234 **** **** 0000",
                                    textAlign: TextAlign.start,

                                    style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "JAMES ALBERT",
                                textAlign: TextAlign.start,

                                style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                              ),
                              Text(
                                "15/6",
                                textAlign: TextAlign.start,

                                style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),

            InputFields(
              textController: TextEditingController(),
              headerText: "",
              hintText: "Card number",
              hasHeader: false,
              onChange: (val) {
                // if (nameError.value != '') {
                //   nameError.value = '';
                // }
              },
            ),
            SizedBox(height: 24),

            InputFields(
              textController: TextEditingController(),
              headerText: "",
              hintText: "Name on card",
              hasHeader: false,
              onChange: (val) {
                // if (nameError.value != '') {
                //   nameError.value = '';
                // }
              },
            ),
            SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: InputFields(
                    textController: TextEditingController(),
                    headerText: "",
                    hintText: "Expiry date",
                    hasHeader: false,
                    onChange: (val) {
                      // if (nameError.value != '') {
                      //   nameError.value = '';
                      // }
                    },
                  ),
                ),
                SizedBox(width: 24),

                Expanded(
                  child: InputFields(
                    textController: TextEditingController(),
                    headerText: "",
                    hintText: "CVV",
                    hasHeader: false,
                    onChange: (val) {
                      // if (nameError.value != '') {
                      //   nameError.value = '';
                      // }
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Checkbox(
                  splashRadius: 10,

                  activeColor: primaryColor.value,
                  value: confirmShippingAddessCheck,
                  onChanged: (value) {
                    confirmShippingAddessCheck = value!;
                    setState(() {});
                  },
                ),
                Expanded(
                  child: Text(
                    "My billing address is the same as my shipping address.",
                    textAlign: TextAlign.start,

                    style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                  ),
                ),
              ],
            ),
            SizedBox(height: 50),
            CustomButton(
              onTap: () {
                appController.isPayWithCard.value = false;
                appController.selectedIndexTabs.value = 2;
                appController.review.value = true;
              },
              title: "Confirm & Continue",
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget qrWidget() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        child: Column(
          children: [
            SizedBox(height: 54),
            Stack(
              children: [
                Container(
                  height: 242,
                  width: 242,
                  decoration: BoxDecoration(color: lightGrey.value),

                  child: Image.asset("assets/images/qr.png"),
                ),
                Positioned(
                  child: Container(
                    height: 242,
                    width: 242,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            Container(
                              height: 36,
                              width: 36,
                              decoration: BoxDecoration(color: lightGrey.value),

                              child: Image.asset("assets/images/leftTop.png"),
                            ),
                            Container(
                              height: 36,
                              width: 36,
                              decoration: BoxDecoration(color: lightGrey.value),

                              child: Image.asset("assets/images/rightTop.png"),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            Container(
                              height: 36,
                              width: 36,
                              decoration: BoxDecoration(color: lightGrey.value),

                              child: Image.asset("assets/images/bleft.png"),
                            ),
                            Container(
                              height: 36,
                              width: 36,
                              decoration: BoxDecoration(color: lightGrey.value),

                              child: Image.asset("assets/images/bright.png"),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                InkWell(
                  onTap: () {
                    appController.selectedIndexTabs.value = 2;
                    appController.scanPay.value = false;
                  },
                  child: Text(
                    "Scan & Pay",
                    textAlign: TextAlign.start,

                    style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                  ),
                ),
              ],
            ),
            SizedBox(height: 64),
            Container(
              width: MediaQuery.of(context).size.width,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(width: 1, color: lightGrey.value),
              ),

              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Order summary",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Amount",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                      ),
                      Text(
                        "\$ 459.39",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Delivery Fee",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                      ),
                      Text(
                        "\$ 10.00",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Discount",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                      ),
                      Text(
                        "\$ 46.50",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  DottedLine(dashColor: grey2.value),

                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total Amount",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                      ),
                      Text(
                        "\$ 422.89",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget paymentwithCryptoList() {
    return Container(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  "Choose a payment method",
                  textAlign: TextAlign.start,

                  style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                ),
              ],
            ),
            SizedBox(height: 24),

            Expanded(
              child: ListView.builder(
                itemCount: coinList.length,
                itemBuilder: (BuildContext context, int index) {
                  return InkWell(
                    onTap: () {
                      appController.scanPay.value = true;
                      appController.cryptolist.value = false;
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Container(
                        height: 72,
                        width: MediaQuery.of(context).size.width,
                        padding: EdgeInsets.only(left: 13, right: 24, bottom: 8, top: 8),

                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(width: 1, color: lightGrey.value),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 56,
                              width: 56,
                              // padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                              child: Image.asset("${coinList[index]['image']}"),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${coinList[index]['title']}",
                                        textAlign: TextAlign.start,

                                        style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "${coinList[index]['subTitle']}",
                                        textAlign: TextAlign.start,

                                        style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                      ),
                                    ],
                                  ),
                                  Icon(Icons.arrow_forward_ios, color: grey3.value),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget payment() {
    return Container(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  "Choose a payment method",
                  textAlign: TextAlign.start,

                  style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Flexible(
                  child: Text(
                    "You will not be charged until you review this order on the next page.",
                    textAlign: TextAlign.start,

                    style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14),

            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,

                itemCount: paymentMethod.length,
                itemBuilder: (BuildContext context, int index) {
                  return InkWell(
                    onTap: () {
                      if (index == 5) {
                        appController.cryptolist.value = true;
                        appController.paymentmethod.value = false;
                      } else if (index == 0) {
                        appController.review.value = true;
                        appController.paymentmethod.value = false;
                        appController.selectedIndexTabs.value = 2;
                        appController.payWithCash.value = true;
                      } else {
                        appController.paymentmethod.value = false;
                        appController.isPayWithCard.value = true;
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Container(
                        height: 96,
                        width: MediaQuery.of(context).size.width,
                        padding: EdgeInsets.only(left: 13, right: 24, bottom: 8, top: 8),

                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(width: 1, color: lightGrey.value),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 70,
                              width: 90,
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                              child: Image.asset("${paymentMethod[index]['image']}"),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${paymentMethod[index]['title']}",
                                        textAlign: TextAlign.start,

                                        style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        "${paymentMethod[index]['subTitle']}",
                                        textAlign: TextAlign.start,

                                        style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                      ),
                                    ],
                                  ),
                                  Icon(Icons.arrow_forward_ios, color: grey3.value),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget shipping() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18.0),
        child: Column(
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(
                    "Enter your detail & shipping address",
                    textAlign: TextAlign.start,
                    style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            InputFields(
              textController: _nameC,
              headerText: "",
              hintText: "Full name",
              hasHeader: false,
              onChange: (val) {
                // if (nameError.value != '') {
                //   nameError.value = '';
                // }
              },
            ),
            SizedBox(height: 24),
            // Row(
            //   children: [
            //     _isVisible==true?
            //     FadeTransition(
            //       opacity: _animation,
            //       child:  CommonWidgets.showErrorMessage(nameError.value),
            //     ):SizedBox(height: 24,),
            //   ],
            // ),
            InputFields(
              textController: _nameC,
              headerText: "",
              hintText: "Phone No",
              hasHeader: false,
              onChange: (val) {
                // if (nameError.value != '') {
                //   nameError.value = '';
                // }
              },
            ),
            SizedBox(height: 24),

            // Row(
            //   children: [
            //     _isVisible==true?
            //     FadeTransition(
            //       opacity: _animation,
            //       child:  CommonWidgets.showErrorMessage(nameError.value),
            //     ):SizedBox(height: 24,),
            //   ],
            // ),
            InputFields(
              textController: _emailC,
              headerText: "",
              hintText: "Email",
              hasHeader: false,
              onChange: (val) {
                // if (emailErr.value != '') {
                //   emailErr.value = '';
                // }
              },
            ),
            SizedBox(height: 24),
            // Row(
            //   children: [
            //     _isVisible==true?
            //     FadeTransition(
            //       opacity: _animation,
            //       child:  CommonWidgets.showErrorMessage(emailErr.value),
            //     ):SizedBox(height: 24,),
            //   ],
            // ),
            InputFields(
              inputType: TextInputType.streetAddress,
              textController: _nameC,
              headerText: "",
              hintText: "Street Address",
              hasHeader: false,
              onChange: (val) {
                if (nameError.value != '') {
                  nameError.value = '';
                }
              },
            ),
            SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: InputFields(
                    inputType: TextInputType.streetAddress,
                    textController: _nameC,
                    headerText: "",
                    hintText: "City",
                    hasHeader: false,
                    onChange: (val) {
                      if (nameError.value != '') {
                        nameError.value = '';
                      }
                    },
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: InputFields(
                    inputType: TextInputType.streetAddress,
                    textController: _nameC,
                    headerText: "",
                    hintText: "Zip Codes",
                    hasHeader: false,
                    onChange: (val) {
                      if (nameError.value != '') {
                        nameError.value = '';
                      }
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),

            InkWell(
              onTap: () {
                showCountryPicker(
                  context: context,
                  //Optional.  Can be used to exclude(remove) one ore more country from the countries list (optional).
                  exclude: <String>['KN', 'MF'],
                  favorite: <String>['SE'],
                  //Optional. Shows phone code before the country name.
                  showPhoneCode: false,

                  onSelect: (Country country) {
                    appController.countryName.value = country.displayName;
                    appController.countryemojy.value = country.flagEmoji;
                    print('Select country: ${country.displayName}');
                    print('Select country: ${country.flagEmoji}');
                  },
                  // Optional. Sets the theme for the country list picker.
                  countryListTheme: CountryListThemeData(
                    backgroundColor: Colors.white,
                    bottomSheetHeight: MediaQuery.of(context).size.height * 0.7,
                    // Optional. Sets the border radius for the bottomsheet.
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(20.0), topRight: Radius.circular(20.0)),
                    // Optional. Styles the search field.
                    inputDecoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(vertical: 0),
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
                      labelText: 'Search',
                      hintText: 'Start typing to search',
                      prefixIcon: const Icon(Icons.search),
                    ),
                    // Optional. Styles the text in the search field
                    searchTextStyle: TextStyle(color: background.value, fontSize: 18),
                  ),
                );
              },
              child: Container(
                height: 50,
                width: MediaQuery.of(context).size.width,
                padding: EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: background.value,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(width: 1, color: hintColor.value),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [Text("${appController.countryemojy.value}"), SizedBox(width: 10), Text("${appController.countryName.value}")]),
                    Icon(Icons.keyboard_arrow_down_rounded, color: darkGrey.value),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            Container(
              height: 104,
              width: MediaQuery.of(context).size.width,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(width: 1, color: lightGrey.value),
              ),
              child: Row(
                children: [
                  Container(
                    height: 72,
                    width: 72,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Color(0xffD9D9D9)),
                    child: Image.asset("assets/images/cart11.png", fit: BoxFit.fill),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Order ID: 56281",
                            style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Lather Strips Watch",
                                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                              ),
                              Text(
                                "\$ 300.50",
                                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "1 Item",
                                style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                              ),
                              Text(
                                "Free Delivery",
                                style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            Row(
              children: [
                Text(
                  "Shipping",
                  style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                ),
              ],
            ),
            SizedBox(height: 16),
            InkWell(
              onTap: () {
                standardShipping = true;
                expressShipping = false;
                print(standardShipping);
                print(expressShipping);
                setState(() {});
              },
              child: Container(
                height: 104,
                width: MediaQuery.of(context).size.width,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(width: 1, color: standardShipping == true ? primaryColor.value : lightGrey.value),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 31,
                      width: 31,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                      child: standardShipping == true ? Image.asset("assets/images/wer.png", fit: BoxFit.fill) : Image.asset("assets/images/Group 38.png", fit: BoxFit.fill),
                    ),
                    SizedBox(width: 24),
                    Expanded(
                      child: Container(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Delivery Time: 4 - 5 days",
                              style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Standard Shipping",
                                  style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Free",
                                  style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
            InkWell(
              onTap: () {
                standardShipping = false;
                expressShipping = true;
                print(standardShipping);
                print(expressShipping);
                setState(() {});
              },
              child: Container(
                height: 104,
                width: MediaQuery.of(context).size.width,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(width: 1, color: expressShipping == true ? primaryColor.value : lightGrey.value),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 31,
                      width: 31,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                      child: expressShipping == true ? Image.asset("assets/images/wer.png", fit: BoxFit.fill) : Image.asset("assets/images/Group 38.png", fit: BoxFit.fill),
                    ),
                    SizedBox(width: 24),
                    Expanded(
                      child: Container(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Delivery Time: 1 - 3 days",
                              style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Express Shipping",
                                  style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "\$ 10.00",
                                  style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            Row(
              children: [
                Text(
                  "Have a coupon code? Enter here.",
                  textAlign: TextAlign.start,

                  style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                ),
              ],
            ),
            SizedBox(height: 8),
            SearchBarField(
              hintText: "Coupon Code",

              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: 18.0),
                child: Container(height: 30, width: 80, child: Image.asset("assets/images/Frame 193.png")),
              ),
              headerText: '',
              hasHeader: false,
              onChange: () {},
            ),
            SizedBox(height: 24),

            Container(
              width: MediaQuery.of(context).size.width,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(width: 1, color: lightGrey.value),
              ),

              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Amount",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                      ),
                      Text(
                        "\$ 459.39",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Delivery Fee",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                      ),
                      Text(
                        "\$ 10.00",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Discount",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                      ),
                      Text(
                        "\$ 46.50",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  DottedLine(dashColor: grey2.value),

                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Total Amount",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                      ),
                      Text(
                        "\$ 422.89",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 24),
            InkWell(
              onTap: () {
                appController.selectedIndexTabs.value = 1;
              },
              child: Container(
                height: 56,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: primaryColor.value),
                child: Center(
                  child: Text(
                    "Place Order",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: lightGrey.value),
                  ),
                ),
              ),
            ),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
