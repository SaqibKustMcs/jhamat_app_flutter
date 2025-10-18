import 'package:get/get.dart';
import '../View/Screens/authModule/SignupScreen/signupScreen.dart';
import '../View/Screens/authModule/LoginScreen/loginScreen.dart';
import '../View/Screens/authModule/Verification/verification.dart';
import '../View/Screens/SplashScreen/splashScreen.dart';
import '../View/Screens/Category/addCategoryScreen.dart';
import '../View/Screens/ChatList/chatList.dart';
import '../View/Screens/ChatDetail/chatDetail.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String verification = '/verification';
  static const String addCategory = '/add-category';
  static const String chatList = '/chat-list';
  static const String chatDetail = '/chat-detail';

  static List<GetPage> routes = [
    GetPage(
      name: splash,
      page: () => SplashScreen(),
    ),
    GetPage(
      name: login,
      page: () => LoginScreen(),
    ),
    GetPage(
      name: signup,
      page: () => const SignupScreen(),
    ),
    GetPage(
      name: verification,
      page: () => Verification(),
    ),
    GetPage(
      name: addCategory,
      page: () => const AddCategoryScreen(),
    ),
    GetPage(
      name: chatList,
      page: () => const ChatListScreen(),
    ),
    GetPage(
      name: chatDetail,
      page: () => ChatDetailScreen(chatRoom: Get.arguments),
    ),
  ];
}
