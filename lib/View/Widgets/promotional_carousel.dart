import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PromotionalCarousel extends StatefulWidget {
  const PromotionalCarousel({super.key});

  @override
  State<PromotionalCarousel> createState() => _PromotionalCarouselState();
}

class _PromotionalCarouselState extends State<PromotionalCarousel> {
  int _currentIndex = 0;
  final CarouselSliderController _carouselController = CarouselSliderController();

  // Promotional data
  final List<Map<String, dynamic>> promotions = [
    {
      "title": "SALE",
      "subtitle": "UPTO",
      "discount": "30%",
      "offText": " OFF",
      "description": "Stylish Smart Watch",
      "buttonText": "Order Now",
      "image": "assets/images/watch 1.png",
      "bgColor": Color(0xffFFF2EE),
      "gradientColors": [Color(0xffFFF2EE), Color(0xffFFE5DC)],
    },
    {
      "title": "NEW ARRIVAL",
      "subtitle": "GET",
      "discount": "50%",
      "offText": " OFF",
      "description": "Latest Electronics",
      "buttonText": "Shop Now",
      "image": "assets/images/watch 1.png", // Use your laptop/phone image
      "bgColor": Color(0xffE8F5E9),
      "gradientColors": [Color(0xffE8F5E9), Color(0xffC8E6C9)],
    },
    {
      "title": "FLASH SALE",
      "subtitle": "SAVE",
      "discount": "40%",
      "offText": " OFF",
      "description": "Premium Accessories",
      "buttonText": "Buy Now",
      "image": "assets/images/watch 1.png", // Use your accessories image
      "bgColor": Color(0xffE3F2FD),
      "gradientColors": [Color(0xffE3F2FD), Color(0xffBBDEFB)],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Carousel Slider
        CarouselSlider.builder(
          carouselController: _carouselController,
          itemCount: promotions.length,
          options: CarouselOptions(
            height: 180,
            viewportFraction: 1.0,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            autoPlayAnimationDuration: const Duration(milliseconds: 800),
            autoPlayCurve: Curves.fastOutSlowIn,
            enlargeCenterPage: false,
            onPageChanged: (index, reason) {
              setState(() {
                _currentIndex = index;
              });
            },
          ),
          itemBuilder: (context, index, realIndex) {
            final promo = promotions[index];
            return _buildPromotionalCard(promo);
          },
        ),

        const SizedBox(height: 12),

        // Dots Indicator
        _buildDotsIndicator(),
      ],
    );
  }

  Widget _buildPromotionalCard(Map<String, dynamic> promo) {
    return GestureDetector(
      onTap: () {
        // Handle tap - navigate to product details or category
        print('Tapped on: ${promo["description"]}');
      },
      child: Container(
        width: MediaQuery.of(context).size.width,
        margin: const EdgeInsets.symmetric(horizontal: 0),
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: promo["gradientColors"], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: const Color(0xff000000).withOpacity(0.08), blurRadius: 10, spreadRadius: 0.0, offset: const Offset(0, 4))],
        ),
        child: Stack(
          children: [
            // Background Pattern
            Positioned.fill(
              child: Container(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [SvgPicture.asset("assets/images/cardbackpic.svg", color: primaryColor.value.withOpacity(0.3))],
                ),
              ),
            ),

            // Content
            Positioned.fill(
              child: Stack(
                children: [
                  // Left side - Text content
                  Positioned(
                    left: 20,
                    top: 10,
                    bottom: 17,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: primaryColor.value.withOpacity(0.2), borderRadius: BorderRadius.circular(4)),
                          child: Text(
                            promo["title"],
                            style: TextStyle(fontSize: 10, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: primaryColor.value, letterSpacing: 1.2),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Subtitle
                        Text(
                          promo["subtitle"],
                          style: TextStyle(fontSize: 22, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                        ),

                        // Discount
                        Row(
                          children: [
                            Text(
                              promo["discount"],
                              style: TextStyle(fontSize: 32, fontFamily: "Nunito Sans", fontWeight: FontWeight.w900, color: primaryColor.value, height: 1.0),
                            ),
                            Text(
                              promo["offText"],
                              style: TextStyle(fontSize: 22, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                            ),
                          ],
                        ),

                        // Description
                        Text(
                          promo["description"],
                          style: TextStyle(fontSize: 11, fontFamily: "Nunito Sans", fontWeight: FontWeight.w500, color: darkGrey.value.withOpacity(0.8)),
                        ),
                        const SizedBox(height: 12),

                        // Button
                        Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          decoration: BoxDecoration(
                            color: primaryColor.value,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [BoxShadow(color: primaryColor.value.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                          ),
                          child: Center(
                            child: Text(
                              promo["buttonText"],
                              style: TextStyle(fontSize: 13, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Right side - Product image
                  Positioned(
                    right: -10,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 160,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [Container(height: 160, width: 160, child: Image.asset(promo["image"], fit: BoxFit.contain))],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDotsIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        promotions.length,
        (index) => GestureDetector(
          onTap: () {
            _carouselController.animateToPage(index);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 8,
            width: _currentIndex == index ? 24 : 8,
            decoration: BoxDecoration(color: _currentIndex == index ? primaryColor.value : Colors.grey.shade300, borderRadius: BorderRadius.circular(4)),
          ),
        ),
      ),
    );
  }
}










