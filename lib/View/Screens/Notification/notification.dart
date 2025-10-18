import 'package:cloth_shop_flutter/Controller/appControllers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:get/get.dart';
import 'package:highlight_text/highlight_text.dart';
import 'package:intl/intl.dart';

import '../../../Constants/colors.dart';
import '../../Widgets/customButton/custombutton.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool status = true;
  late int difTime;
  AppController appController = AppController();
  int daysBetween_wrong1(DateTime date1, DateTime apiTime) {
    difTime = date1.difference(apiTime).inSeconds;
    return date1.difference(apiTime).inSeconds;
  }

  List notificationLists = [
    {"image": "assets/images/Frame 946.png", "text": "Alex sent you a discount offer on his new added products.", "isRead": false, "time": "2023-09-05T11:15:02.669Z"},

    {"image": "assets/images/Frame 946.png", "text": "Review Lather Strips Watch to help the platform by rating the products.", "isRead": true, "time": "2023-08-11T11:25:11.669Z"},
    {"image": "assets/images/cart11.png", "text": "Lather Strips Watch has been delivered.", "isRead": false, "time": "2023-05-11T06:55:56.800Z"},
    {"image": "assets/images/Frame 946.png", "text": "Alex sent you a discount offer on his new added products.", "isRead": false, "time": "2023-03-11T06:55:56.800Z"},
    {"image": "assets/images/cart12.png", "text": "Alex sent you a discount offer on his new added products.", "isRead": false, "time": "2022-05-11T06:55:56.800Z"},
    {"image": "assets/images/cart14.png", "text": "Mike sent you a message.", "isRead": false, "time": "2021-04-11T06:55:56.800Z"},
  ];
  Map<String, HighlightedWord> words = {
    "Lather Strips Watch": HighlightedWord(
      onTap: () {
        print("Flutter");
      },
      textStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
    ),

    "Alex": HighlightedWord(
      onTap: () {
        print("open-source");
      },
      textStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
    ),
    "discount offer": HighlightedWord(
      onTap: () {
        print("open-source");
      },
      textStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
    ),
  };
  String formatTimeAgo(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference < Duration(minutes: 1)) {
      return 'just now';
    } else if (difference < Duration(hours: 1)) {
      final minutes = difference.inMinutes;
      return '$minutes minute${minutes == 1 ? '' : 's'} ago';
    } else if (difference < Duration(days: 1) && time.day == now.day) {
      final format = DateFormat('h:mm a');
      return '${format.format(time)}';
    } else if (difference < Duration(days: 2) && time.day == now.day - 1) {
      final format = DateFormat('h:mm a');
      return 'Yesterday ${format.format(time)}';
    } else if (difference < Duration(days: 30)) {
      final days = difference.inDays;
      return '$days day${days == 1 ? '' : 's'} ago';
    } else {
      final format = DateFormat('MMMM d, y');
      return format.format(time);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: SafeArea(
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
                      "Notifications",
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                    ),
                    InkWell(
                      onTap: () {
                        notificationSettingsBottomSheet(context);
                      },
                      child: Container(
                        height: 40,
                        width: 40,
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(color: lightGrey.value, shape: BoxShape.circle),
                        child: Image.asset("assets/images/settings.png"),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Today",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                    ),
                    Text(
                      "Mark all as read",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: primaryColor.value),
                    ),
                  ],
                ),
                SizedBox(height: 24),
                Expanded(
                  child: ListView.builder(
                    itemCount: notificationLists.length,
                    itemBuilder: (BuildContext context, int index) {
                      final apiTime = notificationLists[index]['time'];
                      DateTime time = DateTime.parse(apiTime);
                      int difTime = DateTime.now().difference(time).inSeconds;
                      print(difTime);

                      //var dateTime =apiTime

                      // final timestamp = DateTime.now().subtract(dateTime);
                      final timestamp = DateTime.now().subtract(Duration(seconds: difTime)); // Replace with your timestamp
                      final formattedTime = formatTimeAgo(timestamp);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          padding: EdgeInsets.all(16),

                          decoration: BoxDecoration(
                            color: notificationLists[index]['isRead'] ? lightGrey.value : background.value,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(width: 1, color: lightGrey.value),
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: 72,
                                width: 72,
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                                child: Image.asset("${notificationLists[index]['image']}"),
                              ),
                              SizedBox(width: 10),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: MediaQuery.of(context).size.width * 0.55,
                                    child: Row(
                                      children: [
                                        Flexible(
                                          child: TextHighlight(
                                            text: "${notificationLists[index]['text']}", // You need to pass the string you want the highlights
                                            words: words, // Your dictionary words
                                            textStyle: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: darkGrey.value),
                                            textAlign: TextAlign.start, // You can use any attribute of the RichText widget
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    "$formattedTime",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  notificationSettingsBottomSheet(BuildContext context) {
    return showModalBottomSheet(
      backgroundColor: Colors.transparent,

      // clipBehavior: Clip.hardEdge,

      // shape: OutlineInputBorder(
      //
      //     // borderSide: BorderSide(color: background.value),
      //     borderRadius: BorderRadius.only(
      //         topRight: Radius.circular(23), topLeft: Radius.circular(23))),
      isDismissible: true,
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Obx(
          () => Container(
            padding: EdgeInsets.only(right: 16, left: 16, bottom: 18, top: 24),
            decoration: BoxDecoration(color: Colors.transparent),
            child: Container(
              height: 660,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    height: 7,
                    width: 105,
                    decoration: BoxDecoration(color: Color(0xffF1F1F1), borderRadius: BorderRadius.circular(100)),
                  ),

                  Container(
                    height: 645,
                    decoration: BoxDecoration(color: Color(0xffFFFFFF), borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18.0),
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SizedBox(width: 30),
                                Text(
                                  "Notification Settings",
                                  textAlign: TextAlign.start,

                                  style: TextStyle(fontSize: 20, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                ),
                                InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: Icon(Icons.clear, color: darkGrey.value),
                                ),
                              ],
                            ),
                            SizedBox(height: 40),
                            notficationsettigsTab(title: "Account", subTitle: "When account needs your attention.", switchValue: appController.account.value),
                            notficationsettigsTab(title: "Chatting", subTitle: "You can turn off your chatting notifications.", switchValue: appController.chatting.value),

                            notficationsettigsTab(
                              title: "Sales",
                              subTitle: "When related sales activity occurs such as when an invoice is overdue.",
                              switchValue: appController.sales.value,
                            ),

                            notficationsettigsTab(title: "Offers", subTitle: "Seasonal and occasional sales offers notifications.", switchValue: appController.offers.value),

                            notficationsettigsTab(title: "Promotional", subTitle: "You can control promotional notifications.", switchValue: appController.promotional.value),

                            notficationsettigsTab(
                              title: "Purchases",
                              subTitle: "When receipt export is ready or your payment is cleared.",
                              switchValue: appController.purchases.value,
                            ),

                            SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                    },
                                    child: Container(
                                      width: MediaQuery.of(context).size.width,
                                      height: 56,
                                      decoration: BoxDecoration(color: lightGrey.value, borderRadius: BorderRadius.circular(10)),
                                      child: Center(
                                        child: Text(
                                          "Cancel",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(fontSize: 16, fontFamily: "Nunito Sans", fontWeight: FontWeight.w600, color: darkGrey.value),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: CustomButton(
                                    onTap: () {
                                      Navigator.pop(context);
                                      // Get.offAll(BottomNavBar());
                                    },
                                    title: 'Save Changes',
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget notficationsettigsTab({String? title, String? subTitle, bool? switchValue}) {
    return Obx(
      () => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Container(
          height: 58,
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      "$title",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w700, color: darkGrey.value),
                    ),

                    Text(
                      "$subTitle",
                      style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
                    ),
                  ],
                ),
              ),
              Container(
                child: FlutterSwitch(
                  activeColor: primaryColor.value,
                  inactiveColor: Color(0xffE8E8E8),
                  inactiveToggleColor: grey2.value,
                  width: 52.0,
                  height: 32.0,
                  valueFontSize: 25.0,
                  toggleSize: 20.0,
                  value: switchValue!,
                  borderRadius: 30.0,
                  padding: 5.0,
                  showOnOff: false,
                  onToggle: (val) {
                    if (title == "Account") {
                      appController.account.value = val;
                    } else if (title == "Chatting") {
                      appController.chatting.value = val;
                    } else if (title == "Sales") {
                      appController.sales.value = val;
                    } else if (title == "Offers") {
                      appController.offers.value = val;
                    } else if (title == "Promotional") {
                      appController.promotional.value = val;
                    } else
                      appController.purchases.value = val;
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// class settingWidget extends StatefulWidget {
//   const settingWidget({super.key});
//
//   @override
//   State<settingWidget> createState() => _settingWidgetState();
// }
//
// class _settingWidgetState extends State<settingWidget> {
//
//   @override
//   Widget build(BuildContext context) {
//     return ;
//   }
// }
