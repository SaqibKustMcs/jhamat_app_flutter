import 'package:cloth_shop_flutter/Controller/appControllers.dart';
import 'package:cloth_shop_flutter/View/Screens/OrderDetail/orderdetail.dart';
import 'package:cloth_shop_flutter/View/Widgets/customButton/custombutton.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';

import '../../../Constants/colors.dart';

class MyOrders extends StatefulWidget {
  bool? backIcon = false;
  MyOrders({this.backIcon, super.key});

  @override
  State<MyOrders> createState() => _MyOrdersState();
}

class _MyOrdersState extends State<MyOrders> with SingleTickerProviderStateMixin {
  AppController appController = AppController();
  late TabController _tabController;

  List processingOrders = [
    {"orderId": "Order ID: 56281", "image": "assets/images/cart11.png", "name": "Lather Strips WatchMon", "price": "\$ 169.99", "itemCount": "1 Item", "status": "Waiting"},
    {"orderId": "Order ID: 16780", "image": "assets/images/cart12.png", "name": "Perfume", "price": "\$ 169.99", "itemCount": "1 Item", "status": "Shipping"},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this, initialIndex: appController.ordersIndexTabs.value);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        appController.ordersIndexTabs.value = _tabController.index;
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => DefaultTabController(
        length: 3,
        child: Scaffold(
          backgroundColor: background.value,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: Column(
                children: [
                  SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      widget.backIcon == true
                          ? InkWell(
                              onTap: () {
                                Get.back();
                              },
                              child: Container(
                                height: 40,
                                width: 40,
                                decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                                child: Icon(Icons.arrow_back, color: grey3.value),
                              ),
                            )
                          : SizedBox(height: 40, width: 40),
                      Text(
                        "My Orders",
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                      ),
                      SizedBox(width: 40),
                    ],
                  ),
                  SizedBox(height: 12),
                  // TabBar
                  TabBar(
                    controller: _tabController,
                    indicatorColor: primaryColor.value,
                    labelColor: darkGrey.value,
                    unselectedLabelColor: grey2.value,
                    labelStyle: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600),
                    unselectedLabelStyle: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400),
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: UnderlineTabIndicator(borderSide: BorderSide(width: 2, color: primaryColor.value)),
                    tabs: [
                      Tab(text: "Processing"),
                      Tab(text: "Completed"),
                      Tab(text: "Cancelled"),
                    ],
                  ),
                  SizedBox(height: 24),

                  // TabBarView
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        processingOrders.length < 1 ? emptyOrderList() : processingOrder(),
                        processingOrders.length < 1 ? emptyOrderList() : completedOrder(),
                        processingOrders.length < 1 ? emptyOrderList() : cancelOrder(),
                      ],
                    ),
                  ),

                  processingOrders.length <= 1
                      ? SizedBox(height: 0, width: 0)
                      : Column(
                          children: [
                            SizedBox(height: 24),
                            DottedBorder(
                              // borderType: BorderType.RRect,
                              //
                              // color: primaryColor.value,
                              // strokeWidth: 1,
                              //
                              // radius: Radius.circular(8),
                              child: ClipRect(
                                // clipBehavior: Clip.hardEdge,
                                // borderRadius: BorderRadius.all(Radius.circular(12)),
                                child: Container(
                                  height: 56,
                                  width: MediaQuery.of(context).size.width,
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(18)),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add, color: primaryColor.value, size: 20),
                                      Text(
                                        " Add more items",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 34),
                          ],
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget processingOrder() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: processingOrders.length,
            itemBuilder: (BuildContext context, int index) {
              return InkWell(
                onTap: () {
                  Get.to(() => OrderDetail(orderId: processingOrders[index]["orderId"]), transition: Transition.rightToLeftWithFade);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Container(
                    height: 104,
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: lightGrey.value),
                    child: Row(
                      children: [
                        Container(
                          height: 72,
                          width: 72,
                          decoration: BoxDecoration(color: grey2.value, borderRadius: BorderRadius.circular(12)),
                          child: Image.asset("${processingOrders[index]['image']}", fit: BoxFit.fill),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "${processingOrders[index]['orderId']}",
                                  textAlign: TextAlign.start,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                ),
                                SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 100,
                                      child: Text(
                                        "${processingOrders[index]['name']}",
                                        textAlign: TextAlign.start,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                                      ),
                                    ),
                                    Text(
                                      "${processingOrders[index]['price']}",
                                      textAlign: TextAlign.start,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "${processingOrders[index]['itemCount']}",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                    ),
                                    Text(
                                      "${processingOrders[index]['status']}",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: "Nunito Sans",
                                        fontWeight: FontWeight.w400,
                                        color: processingOrders[index]['status'] == "Waiting" ? primaryColor.value : greenCardColor.value,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget cancelOrder() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: processingOrders.length,
            itemBuilder: (BuildContext context, int index) {
              return InkWell(
                onTap: () {
                  Get.to(() => OrderDetail(orderId: processingOrders[index]["orderId"]), transition: Transition.rightToLeftWithFade);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Container(
                    height: 104,
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: lightGrey.value),
                    child: Row(
                      children: [
                        Container(
                          height: 72,
                          width: 72,
                          decoration: BoxDecoration(color: grey2.value, borderRadius: BorderRadius.circular(12)),
                          child: Image.asset("${processingOrders[index]['image']}", fit: BoxFit.fill),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "${processingOrders[index]['orderId']}",
                                  textAlign: TextAlign.start,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                ),
                                SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      width: 100,
                                      child: Text(
                                        "${processingOrders[index]['name']}",
                                        textAlign: TextAlign.start,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                                      ),
                                    ),
                                    Text(
                                      "${processingOrders[index]['price']}",
                                      textAlign: TextAlign.start,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      "${processingOrders[index]['itemCount']}",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                    ),
                                    Text(
                                      "Cancelled",
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget completedOrder() {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: processingOrders.length,
            itemBuilder: (BuildContext context, int index) {
              return InkWell(
                onTap: () {
                  Get.to(() => OrderDetail(orderId: processingOrders[index]["orderId"]), transition: Transition.rightToLeftWithFade);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Container(
                    height: 104,
                    width: MediaQuery.of(context).size.width,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: lightGrey.value),
                    child: Row(
                      children: [
                        Container(
                          height: 72,
                          width: 72,
                          decoration: BoxDecoration(color: grey2.value, borderRadius: BorderRadius.circular(12)),
                          child: Image.asset("${processingOrders[index]['image']}", fit: BoxFit.fill),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      "${processingOrders[index]['orderId']}",
                                      textAlign: TextAlign.start,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                    ),
                                    SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          width: 100,
                                          child: Text(
                                            "${processingOrders[index]['name']}",
                                            textAlign: TextAlign.start,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "${processingOrders[index]['itemCount']}",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  height: 32,
                                  width: 81,
                                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(4), color: primaryColor.value),
                                  child: Center(
                                    child: Text(
                                      "Re-order",
                                      textAlign: TextAlign.center,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget emptyOrderList() {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [
          SizedBox(height: 30),
          Column(
            children: [
              Container(
                height: 140,
                width: 140,
                padding: EdgeInsets.all(35),
                decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                child: Image.asset("assets/images/cart.png"),
              ),
              SizedBox(height: 24),
              Text(
                "No Orders",
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
              ),
              SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 36.0),
                child: Text(
                  "You have no orders yet. Explore and order according to your wish.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 38.0),
            child: CustomButton(title: "Go to home & explore"),
          ),
        ],
      ),
    );
  }
}
