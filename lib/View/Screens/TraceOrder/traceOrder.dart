import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Traceorder extends StatelessWidget {
  const Traceorder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(color: background.value),
            child: Image.asset("assets/images/map.png", fit: BoxFit.fill),
          ),
          Positioned(
            child: SafeArea(
              child: Container(
                height: MediaQuery.of(context).size.height,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,

                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 24, bottom: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () {
                                Get.back();
                              },
                              child: Container(
                                height: 40,
                                width: 40,
                                decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                                child: Icon(Icons.arrow_back, color: grey3.value),
                              ),
                            ),
                            Text(
                              "Trace Your Order",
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
                      Image.asset("assets/images/ordertracing.png"),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 18.0),
                        child: Container(
                          height: 250,
                          width: MediaQuery.of(context).size.width,
                          padding: EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [Color(0xffE07A5F), Color(0xffF25328)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                height: 96,
                                width: MediaQuery.of(context).size.width,
                                padding: EdgeInsets.all(10),

                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: Color(0xffF5F5F5).withOpacity(0.3)),
                                child: Row(
                                  children: [
                                    Container(
                                      height: 64,
                                      width: 64,
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Color(0xffF5F5F5).withOpacity(0.3)),
                                      child: Image.asset("assets/images/userImage.png", fit: BoxFit.fill),
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Container(
                                                width: 110,
                                                child: Text(
                                                  "Herbert Lucas",
                                                  textAlign: TextAlign.start,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: background.value),
                                                ),
                                              ),
                                              Text(
                                                "Delivery Boy",
                                                textAlign: TextAlign.center,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
                                              ),
                                            ],
                                          ),
                                          Container(
                                            height: 32,
                                            width: 32,
                                            padding: EdgeInsets.all(7),
                                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: darkGrey.value),
                                            child: Image.asset("assets/images/messageIcon.png"),
                                          ),
                                          SizedBox(width: 4),

                                          Container(
                                            height: 32,
                                            width: 32,
                                            padding: EdgeInsets.all(8),
                                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: darkGrey.value),
                                            child: Image.asset("assets/images/phone.png"),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(height: 16, width: 12, child: Image.asset("assets/images/location.png")),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            "8502 Preston Rd. Inglewood, Maine 98380",
                                            textAlign: TextAlign.start,
                                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                height: 42,
                                width: MediaQuery.of(context).size.width,
                                decoration: BoxDecoration(color: darkGrey.value, borderRadius: BorderRadius.circular(8)),
                                child: Center(
                                  child: Text(
                                    "Your order will be delivered within 4 hours.",
                                    textAlign: TextAlign.start,
                                    style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
