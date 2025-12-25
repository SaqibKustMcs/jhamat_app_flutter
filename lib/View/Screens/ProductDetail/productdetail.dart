import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloth_shop_flutter/View/Screens/MyCart/myCart.dart';
import 'package:cloth_shop_flutter/Controllers/Cart/cart_controller.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../Constants/colors.dart';
import '../../../Models/Product/product_model.dart';
import '../../Widgets/searchBar.dart';
import '../../Widgets/animated_add_to_cart.dart';

class ProductDetail extends StatefulWidget {
  final ProductModel? product;
  
  const ProductDetail({super.key, this.product});

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  late double _current = 0.0;
  bool isFav = false;
  int quantity = 1;
  final GlobalKey cartIconKey = GlobalKey();
  final CartController cartController = Get.find<CartController>();
  
  List images1 = ["assets/images/watch1 1.png", "assets/images/watch1 2.png", "assets/images/watch1 3.png", "assets/images/watch1 4.png"];

  List images = ["assets/images/watch1 5.png", "assets/images/watch1 1.png", "assets/images/watch1 2.png", "assets/images/watch1 3.png", "assets/images/watch1 4.png"];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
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
                      "Watches",
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                    ),
                    InkWell(
                      onTap: () {
                        Get.to(() => MyCart(), transition: Transition.rightToLeftWithFade);
                      },
                      child: Container(
                        key: cartIconKey,
                        height: 40,
                        width: 40,
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                        child: Stack(
                          children: [
                            SvgPicture.asset("assets/images/cartblak.svg"),
                            // Cart badge
                            Obx(() {
                              if (cartController.cartItemCount.value > 0) {
                                return Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Container(
                                    padding: EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: primaryColor.value,
                                      shape: BoxShape.circle,
                                    ),
                                    constraints: BoxConstraints(
                                      minWidth: 16,
                                      minHeight: 16,
                                    ),
                                    child: Center(
                                      child: Text(
                                        cartController.cartItemCount.value > 99
                                            ? '99+'
                                            : cartController.cartItemCount.value.toString(),
                                        style: TextStyle(
                                          color: btnTxtColor.value,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }
                              return SizedBox.shrink();
                            }),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Stack(
                children: [
                  Container(
                    height: 400,
                    width: MediaQuery.of(context).size.width,
                    child: Column(children: [SizedBox(height: 132), Image.asset("assets/images/bgPd.png")]),
                  ),
                  Positioned(
                    child: Column(
                      children: [
                        CarouselSlider(
                          options: CarouselOptions(
                            height: 275.0,
                            viewportFraction: 1.0,
                            onPageChanged: (index, reason) {
                              setState(() {
                                _current = double.parse(index.toString());
                                print("${_current}");
                              });
                            },
                          ),
                          items: images.map((i) {
                            return Builder(
                              builder: (BuildContext context) {
                                return Container(
                                  width: MediaQuery.of(context).size.width,
                                  margin: EdgeInsets.symmetric(horizontal: 5.0),
                                  decoration: BoxDecoration(color: Colors.transparent),
                                  child: Center(child: Image.asset("$i")),
                                );
                              },
                            );
                          }).toList(),
                        ),
                        Container(
                          height: 17,
                          padding: EdgeInsets.symmetric(horizontal: 5),

                          decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(8)),
                          child: DotsIndicator(
                            reversed: false,
                            mainAxisAlignment: MainAxisAlignment.center,
                            dotsCount: images.length,
                            position: _current,
                            decorator: DotsDecorator(
                              spacing: EdgeInsets.symmetric(horizontal: 2),

                              size: Size.square(5.0),
                              color: grey3.value,
                              activeSize: Size(29.0, 5),
                              activeColor: primaryColor.value,
                              activeShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        Container(
                          height: 60,
                          padding: EdgeInsets.symmetric(horizontal: 50),
                          child: ListView.builder(
                            // padding: EdgeInsets.symmetric(horizontal: 80),
                            scrollDirection: Axis.horizontal,
                            itemCount: images1.length,
                            itemBuilder: (BuildContext context, int index) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Container(
                                  height: 50,
                                  width: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(width: 0.5, color: grey2.value),
                                  ),
                                  child: Image.asset("${images1[index]}"),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 24,
                          decoration: BoxDecoration(color: darkGrey.value, borderRadius: BorderRadius.circular(8)),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(
                                "Free Shipping",
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: background.value),
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            isFav == true ? isFav = false : isFav = true;
                            setState(() {});
                          },
                          child: Container(
                            height: 40,
                            width: 40,
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                            child: Icon(isFav == true ? Icons.favorite : Icons.favorite_border, color: isFav == true ? primaryColor.value : grey3.value),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    Row(
                      children: [
                        Text(
                          "Smart Watch",
                          textAlign: TextAlign.start,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 25, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        Row(
                          children: [
                            Text(
                              "Reviews",
                              textAlign: TextAlign.start,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                            ),
                            SizedBox(width: 6),
                            Text(
                              "(130)",
                              textAlign: TextAlign.start,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.star, color: Color(0xffEDB539), size: 18),
                            SizedBox(width: 6),
                            Text(
                              "4.8 / 5.0",
                              textAlign: TextAlign.start,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey2.value),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    Text(
                      "Lorem ipsum dolor sit amet consectetur. Urna fringilla a amet aliquam odio ut pretium. Praesent viverra habitant velit mattis in sodales cursus facilisi aliquet. ",
                      textAlign: TextAlign.start,

                      style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                    ),
                    SizedBox(height: 24),
                    Row(
                      children: [
                        Text(
                          "\$ 37.99",
                          textAlign: TextAlign.start,

                          style: TextStyle(fontSize: 25, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                        ),
                      ],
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

                    Row(
                      children: [
                        Container(height: 32, width: 110, child: Image.asset("assets/images/Frame 199.png")),
                        Text(
                          "200+ people have added this to cart.",
                          textAlign: TextAlign.start,

                          style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                  ],
                ),
              ),
              Container(
                height: 100,
                width: MediaQuery.of(context).size.width,
                padding: EdgeInsets.symmetric(horizontal: 23, vertical: 0),
                decoration: BoxDecoration(
                  color: background.value,
                  boxShadow: [BoxShadow(blurRadius: 10, spreadRadius: 0, color: Color(0xff000000).withOpacity(0.05))],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 36,
                      width: 92,
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: lightGrey.value),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          InkWell(
                            onTap: () {
                              if (quantity > 1) {
                                setState(() {
                                  quantity--;
                                });
                              }
                            },
                            child: Container(
                              height: 20,
                              width: 20,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(width: 1, color: primaryColor.value),
                                color: background.value,
                              ),
                              child: Center(child: Icon(CupertinoIcons.minus, size: 10, color: primaryColor.value)),
                            ),
                          ),
                          Text(
                            quantity.toString().padLeft(2, '0'),
                            textAlign: TextAlign.start,
                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: Color(0xff000000)),
                          ),
                          InkWell(
                            onTap: () {
                              setState(() {
                                quantity++;
                              });
                            },
                            child: Container(
                              height: 20,
                              width: 20,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(width: 1, color: primaryColor.value),
                                color: primaryColor.value,
                              ),
                              child: Center(child: Icon(CupertinoIcons.add, size: 10, color: background.value)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 32),
                    Expanded(
                      child: widget.product != null
                          ? AnimatedAddToCartButton(
                              product: widget.product!,
                              quantity: quantity,
                              cartIconKey: cartIconKey,
                              isLarge: true,
                              onAdded: () {
                                // Optional: Navigate to cart or show success
                              },
                            )
                          : AnimatedAddToCartButton(
                              product: ProductModel(
                                id: 'temp',
                                name: 'Smart Watch',
                                price: 37.99,
                                currency: 'USD',
                                images: ['assets/images/watch1 1.png'],
                                stock: 100,
                              ),
                              quantity: quantity,
                              cartIconKey: cartIconKey,
                              isLarge: true,
                              onAdded: () {
                                // Optional: Navigate to cart or show success
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
