import 'dart:ui' as BorderType;

import 'package:cloth_shop_flutter/View/Screens/Checkout/checkout.dart';
import 'package:cloth_shop_flutter/Controllers/Cart/cart_controller.dart';
import 'package:cloth_shop_flutter/Models/Cart/cart_item_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';

import '../../../Constants/colors.dart';

class MyCart extends StatefulWidget {
  const MyCart({super.key});

  @override
  State<MyCart> createState() => _MyCartState();
}

class _MyCartState extends State<MyCart> {
  final CartController cartController = Get.find<CartController>();
  final Map<String, bool> selectedItems = {}; // Track selected items

  @override
  void initState() {
    super.initState();
    // Initialize all items as selected
    for (var item in cartController.cartItems) {
      selectedItems[item.id] = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NotificationListener<OverscrollIndicatorNotification>(
        onNotification: (OverscrollIndicatorNotification? overscroll) {
          overscroll!.disallowIndicator();
          return true;
        },

        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Column(
              children: [
                SizedBox(height: 24),
                Row(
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
                      "My Cart",
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                    ),
                    SizedBox(width: 50),
                  ],
                ),
                SizedBox(height: 20),
                Expanded(
                  child: Obx(() {
                    if (cartController.cartItems.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart_outlined, size: 80, color: grey2.value),
                            SizedBox(height: 16),
                            Text(
                              'Your cart is empty',
                              style: TextStyle(fontSize: 18, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Add items to your cart to continue',
                              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      itemCount: cartController.cartItems.length,
                      itemBuilder: (BuildContext context, int index) {
                        final cartItem = cartController.cartItems[index];
                        final isSelected = selectedItems[cartItem.id] ?? true;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Container(
                            decoration: BoxDecoration(color: Color(0xFFFFC0B3), borderRadius: BorderRadius.circular(12)),
                            child: Slidable(
                              closeOnScroll: true,
                              key: ValueKey(cartItem.id),
                              endActionPane: ActionPane(
                                motion: ScrollMotion(),
                                children: [
                                  SlidableAction(
                                    autoClose: true,
                                    spacing: 10,
                                    padding: EdgeInsets.zero,
                                    onPressed: (context) {
                                      cartController.removeFromCart(cartItem.id);
                                      selectedItems.remove(cartItem.id);
                                    },
                                    borderRadius: BorderRadius.circular(8),
                                    backgroundColor: Color(0xFFFFC0B3),
                                    foregroundColor: primaryColor.value,
                                    icon: Icons.delete_outlined,
                                  ),
                                ],
                              ),
                              child: Container(
                                height: 104,
                                width: MediaQuery.of(context).size.width,
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(12)),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            setState(() {
                                              selectedItems[cartItem.id] = !isSelected;
                                            });
                                          },
                                          child: Container(
                                            height: 24,
                                            width: 24,
                                            decoration: BoxDecoration(color: isSelected ? primaryColor.value : grey2.value, borderRadius: BorderRadius.circular(4)),
                                            child: Center(child: Icon(Icons.check, size: 15, color: Color(0xffFFFFFF))),
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Container(
                                          height: 72,
                                          width: 72,
                                          decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: lightGrey.value),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: cartItem.product.primaryImage != null
                                                ? CachedNetworkImage(
                                                    imageUrl: cartItem.product.primaryImage!,
                                                    fit: BoxFit.cover,
                                                    placeholder: (context, url) =>
                                                        Center(child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(primaryColor.value))),
                                                    errorWidget: (context, url, error) => Icon(Icons.image, color: grey2.value),
                                                  )
                                                : Icon(Icons.image, color: grey2.value),
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: 120,
                                              child: Text(
                                                cartItem.product.name ?? 'Unnamed Product',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                              ),
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              cartItem.formattedTotalPrice,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Container(
                                      height: 36,
                                      width: 72,
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: Colors.transparent),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              cartController.decreaseQuantity(cartItem.id);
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
                                            cartItem.quantity.toString().padLeft(2, '0'),
                                            textAlign: TextAlign.start,
                                            style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: Color(0xff000000)),
                                          ),
                                          InkWell(
                                            onTap: () {
                                              cartController.increaseQuantity(cartItem.id);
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
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
                Container(
                  padding: EdgeInsets.only(top: 16, bottom: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DottedBorder(
                        options: RectDottedBorderOptions(color: primaryColor.value),

                        child: ClipRect(
                          clipBehavior: Clip.antiAlias,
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
                      SizedBox(height: 16),
                      Divider(height: 1, color: lightGrey.value, thickness: 1),
                      SizedBox(height: 16),
                      Obx(() {
                        final selectedItemsTotal = cartController.cartItems.where((item) => selectedItems[item.id] ?? true).fold(0.0, (sum, item) => sum + item.totalPrice);
                        final deliveryFee = 10.0;
                        final discount = selectedItemsTotal * 0.1; // 10% discount
                        final totalAmount = selectedItemsTotal + deliveryFee - discount;

                        return Column(
                          mainAxisSize: MainAxisSize.min,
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
                                  cartController.cartItems.isNotEmpty
                                      ? '${cartController.cartItems.first.product.currency ?? 'PKR'} ${selectedItemsTotal.toStringAsFixed(2)}'
                                      : 'PKR 0.00',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Delivery Fee",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                ),
                                Text(
                                  cartController.cartItems.isNotEmpty
                                      ? '${cartController.cartItems.first.product.currency ?? 'PKR'} ${deliveryFee.toStringAsFixed(2)}'
                                      : 'PKR 0.00',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Discount",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                ),
                                Text(
                                  cartController.cartItems.isNotEmpty ? '${cartController.cartItems.first.product.currency ?? 'PKR'} ${discount.toStringAsFixed(2)}' : 'PKR 0.00',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value),
                                ),
                              ],
                            ),
                            SizedBox(height: 20),
                            DottedLine(dashColor: grey2.value),
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Total Amount",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                ),
                                Text(
                                  cartController.cartItems.isNotEmpty
                                      ? '${cartController.cartItems.first.product.currency ?? 'PKR'} ${totalAmount.toStringAsFixed(2)}'
                                      : 'PKR 0.00',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                ),
                              ],
                            ),
                          ],
                        );
                      }),
                      SizedBox(height: 16),
                      Obx(() {
                        final hasItems = cartController.cartItems.isNotEmpty;
                        return InkWell(
                          onTap: hasItems
                              ? () {
                                  Get.to(() => Checkout(), transition: Transition.rightToLeftWithFade);
                                }
                              : null,
                          child: Container(
                            height: 56,
                            width: MediaQuery.of(context).size.width,
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), color: hasItems ? primaryColor.value : grey2.value),
                            child: Center(
                              child: Text(
                                "Check Out",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: hasItems ? lightGrey.value : grey3.value),
                              ),
                            ),
                          ),
                        );
                      }),
                      SizedBox(height: 8), // Add bottom padding for safe area
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
