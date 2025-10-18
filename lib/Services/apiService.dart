import 'dart:io';


import 'package:dio/dio.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Controller/appControllers.dart';
import 'package:get/get.dart' as getX;

import 'dataService.dart';

class ApiService {
  final appController = Get.find<AppController>();
  //
  // Future getAllUsers(
  //     {int? limit,
  //     int? offset,
  //     bool? showLoader,
  //     String? method = 'Add'}) async {
  //   if(showLoader != false){
  //     // appController.allUserLoader.value = true;
  //   }
  //   // }
  //
  //
  //   Response? response = await DataService()
  //       .genericDioGetCall('getAllUsers?offset=$offset&limit=$limit');
  //   String res = '';
  //   print("response $response");
  //   if (response!.statusCode! <= 201) {
  //     res = 'OK';
  //     appController.allUserLoader.value = false;
  //     if (method == 'Add') {
  //       appController.allUsers.addAll((response.data as List)
  //           .map((x) => AllUsersModel.fromJson(x))
  //           .toList());
  //       print("=========================${appController.allUsers}");
  //     } else {
  //       appController.allUsers.value = (response.data as List)
  //           .map((x) => AllUsersModel.fromJson(x))
  //           .toList();
  //     }
  //   } else {
  //     appController.allUserLoader.value = false;
  //   }
  //   return res;
  // }
  //
  // Future getReadMessages(
  //     {int? limit,
  //     int? offset,
  //     String? chatId,
  //     String? userId,
  //     String? lastMessage,
  //     bool? showLoader,
  //     String? method}) async {
  //   appController.allUserLoader.value = true;
  //
  //   Response? response = await DataService().genericDioGetCall(
  //       'https://chatapi.blockyfy.com/getReadMessages?offset=0&limit=10&chatId=$chatId&userId=$userId&messageId=$lastMessage');
  //   String res = '';
  //   print("response $response");
  //   if (response!.statusCode! <= 201) {
  //     res = 'OK';
  //   } else {
  //     appController.allUserLoader.value = false;
  //   }
  //   return res;
  // }
  //
  // Future getAllChats(
  //     {int? limit, int? offset, bool? showLoader, String? method}) async {
  //   //appController.projectsSuggestionsList.value = [];
  //
  //   if(showLoader != false){
  //     appController.allChatLoader.value = true;
  //   }
  //   final SharedPreferences prefs = await SharedPreferences.getInstance();
  //
  //   var myId = await prefs.get("id");
  //   print(".....................myid  ${myId}");
  //
  //
  //   print("================================================================");
  //   Response? response = await DataService().genericDioGetCall(
  //       'getAllChats?offset=$offset&limit=$limit&userId=${myId}');
  //   String res = '';
  //   // print("response $response");
  //
  //   if (response!.statusCode! <= 201) {
  //     res = 'OK';
  //     appController.allChatLoader.value = false;
  //     if (method == 'Add') {
  //       appController.allChats.addAll(
  //           (response.data as List).map((x) => ChatModel.fromJson(x)).toList());
  //       // print("=========================${appController.allChats}");
  //       appController.allChatLoader.value = false;
  //     } else {
  //       appController.allChats.value =
  //           (response.data as List).map((x) => ChatModel.fromJson(x)).toList();
  //       appController.allChatLoader.value = false;
  //     }
  //   } else {
  //     appController.allChatLoader.value = false;
  //   }
  //   return res;
  // }
  //
  // Future getChatsMessages(
  //     {int? limit,
  //     int? offset,
  //     String? chatId,
  //     String? userId,
  //     bool? showLoader,
  //     String? method}) async {
  //   if(showLoader != false){
  //     appController.getMessagesLoader.value = true;
  //   }
  //
  //   final SharedPreferences prefs = await SharedPreferences.getInstance();
  //
  //   var myId = await prefs.get("id");
  //   print(".....................myid  ${myId}");
  //
  //   Response? response = await DataService().genericDioGetCall(
  //       'getChatMessages?offset=$offset&limit=$limit&chatId=$chatId&userId=${myId}');
  //   String res = '';
  //
  //   if (response!.statusCode! <= 201) {
  //     res = 'OK';
  //     appController.getMessagesLoader.value = false;
  //     if (method == 'Add') {
  //       appController.messages.addAll((response.data as List)
  //           .map((x) => MessageModel.fromJson(x))
  //           .toList());
  //       appController.getMessagesLoader.value = false;
  //     } else {
  //       appController.messages.value = (response.data as List)
  //           .map((x) => MessageModel.fromJson(x))
  //           .toList();
  //       appController.getMessagesLoader.value = false;
  //     }
  //   } else {
  //     appController.getMessagesLoader.value = false;
  //   }
  //   return res;
  // }
  //
  // Future<Object> createGroup(
  //     {required String title,
  //     required String ownerId,
  //     required String recieverId,
  //     required bool chatType}) async {
  //   chatType == true ? null : appController.singleUserApiCall.add(recieverId);
  //
  //   appController.createChatLoader.value = true;
  //   chatType == true
  //       ? appController.groupUserApiCall.add(ownerId)
  //       : appController.singleUserApiCall.add(ownerId);
  //   print(appController.singleUserApiCall.value);
  //   print(chatType);
  //   final SharedPreferences prefs = await SharedPreferences.getInstance();
  //
  //   var myId = await prefs.get("id");
  //   print(".....................title  ${title}");
  //
  //   var dataObj = {
  //     "title": "$title",
  //     "ownerUserId": "${myId}",
  //     "userIds": chatType == true
  //         ? appController.groupUserApiCall.value
  //         : appController.singleUserApiCall.value,
  //     "isMultiple": chatType,
  //   };
  //   String res = '';
  //   Response? response =
  //       await DataService().genericDioPostCall('create', data: dataObj);
  //   if (response!.statusCode! <= 201) {
  //     appController.createChatLoader.value = false;
  //
  //     res = 'OK';
  //     print(response);
  //     appController.singleUserApiCall.value.clear();
  //     appController.groupUserApiCall.value.clear();
  //     Fluttertoast.showToast(msg: "create chat successfully");
  //     Get.offAll(AllChats());
  //
  //     // appController.updatePhoneNumberLoader.value = false;
  //   } else {
  //     Fluttertoast.showToast(msg: "Chat not create");
  //     appController.singleUserApiCall.value.clear();
  //     appController.groupUserApiCall.value.clear();
  //     appController.createChatLoader.value = false;
  //
  //     // appController.updatePhoneNumberLoader.value = false;
  //   }
  //   appController.createChatLoader.value = false;
  //
  //   return res;
  // }
  //
  // Future<Object> onlineFunction({
  //   required String status,
  //   required String userId,
  // }) async {
  //   var dataObj = {
  //     "status": "$status",
  //     "userId": "${userId}",
  //   };
  //   String res = '';
  //   Response? response = await DataService()
  //       .genericDioPostCall('updateUserStatus', data: dataObj);
  //   if (response!.statusCode! <= 201) {
  //     res = 'OK';
  //     print(response);
  //   } else {
  //     print("error");
  //   }
  //
  //   return res;
  // }
  //
  // Future<Object> addUserToChat({
  //   required String chatId,
  //   required String userId,
  //   required String moderatorId,
  // }) async {
  //   appController.addUserToChatLoader.value = true;
  //
  //   var dataObj = {
  //     "chatId": "$chatId",
  //     "userId": "${userId}",
  //     "moderatorId": "${moderatorId}",
  //   };
  //   String res = '';
  //   Response? response =
  //       await DataService().genericDioPostCall('addUserToChat', data: dataObj);
  //   if (response!.statusCode! <= 201) {
  //     appController.addUserToChatLoader.value = false;
  //
  //     res = 'OK';
  //     print(response);
  //   } else {
  //     appController.addUserToChatLoader.value = false;
  //
  //     print("error");
  //   }
  //   appController.addUserToChatLoader.value = false;
  //
  //   return res;
  // }
  //
  // Future<Object> makeModerator({
  //   required String chatId,
  //   required String userId,
  //   required String moderatorId,
  // }) async {
  //   appController.addUserToChatLoader.value = true;
  //   var dataObj = {
  //     "chatId": "$chatId",
  //     "userId": "${userId}",
  //     "moderatorId": "${moderatorId}",
  //   };
  //   String res = '';
  //   Response? response =
  //       await DataService().genericDioPostCall('makeModerator', data: dataObj);
  //   if (response!.statusCode! <= 201) {
  //     appController.makeModeratorLoader.value = false;
  //
  //     res = 'OK';
  //     print(response);
  //   } else {
  //     appController.makeModeratorLoader.value = false;
  //
  //     print("error");
  //   }
  //   appController.makeModeratorLoader.value = false;
  //
  //   return res;
  // }
  //
  // Future<Object> updateUserStatus({
  //   required String status,
  //   required String userId,
  // }) async {
  //   appController.updateUserStatusLoader.value = true;
  //   var dataObj = {
  //     "status": "$status",
  //     "userId": "${userId}",
  //   };
  //   String res = '';
  //   Response? response = await DataService()
  //       .genericDioPostCall('updateUserStatus', data: dataObj);
  //   if (response!.statusCode! <= 201) {
  //     appController.updateUserStatusLoader.value = false;
  //
  //     res = 'OK';
  //     print(response);
  //   } else {
  //     appController.updateUserStatusLoader.value = false;
  //
  //     print("error");
  //   }
  //   appController.makeModeratorLoader.value = false;
  //
  //   return res;
  // }
  //
  // Future<Object> isFavourite({
  //   required bool isFavourite,
  //   required String userId,
  //   required String chatId,
  // }) async {
  //   var dataObj = {
  //     "chatId": "$chatId",
  //     "userId": "${userId}",
  //     "isFavourite": "${isFavourite}",
  //   };
  //   String res = '';
  //   Response? response = await DataService()
  //       .genericDioPostCall('markChatFavourtie', data: dataObj);
  //   if (response!.statusCode! <= 201) {
  //     res = 'OK';
  //     print(response);
  //   } else {
  //     print("error");
  //   }
  //
  //   return res;
  // }
  //
  // Future<Object> signUp({
  //   required String name,
  //   required String email,
  //   required String password,
  //   required String pic,
  //   required String color,
  // }) async {
  //   appController.signupLoader.value = true;
  //   var dataObj = {
  //     "email": "$email",
  //     "password": "$password",
  //     "name": "$name",
  //     "pic": "$pic",
  //     "color": "$color",
  //   };
  //
  //   String res = '';
  //   //
  //   Response? response =
  //       await DataService().genericDioPostCall('auth/signup', data: dataObj);
  //
  //   AuthServices().signUp(email: email, password: password);
  //
  //   appController.signupLoader.value = false;
  //
  //   print(response!.statusCode);
  //   if (response!.statusCode! <= 201) {
  //     Get.to(() => VerifyEmail(email: "$email"));
  //
  //     res = 'OK';
  //
  //     appController.signupLoader.value = false;
  //   } else {
  //     appController.signupLoader.value = false;
  //   }
  //   return res;
  // }
  //
  // Future<Object> verifyEmail({
  //   required String email,
  //   required String otp,
  // }) async {
  //   appController.verifyEmailLoader.value = true;
  //   var varifyEmail = {
  //     "email": "$email",
  //     "otp": "$otp",
  //   };
  //   print(varifyEmail);
  //   String res = '';
  //
  //   Response? response1 = await DataService()
  //       .genericDioPostCall('auth/verifyEmail', data: varifyEmail);
  //   if (response1!.statusCode! <= 201) {
  //     appController.verifyEmailLoader.value = false;
  //
  //     res = 'OK';
  //     showToast("Verify successfully");
  //     Get.to(() => LoginScreen());
  //   } else {
  //     appController.verifyEmailLoader.value = false;
  //     Get.to(() => SignUpScreen());
  //     showToast("Verification failed");
  //   }
  //   appController.verifyEmailLoader.value = true;
  //
  //   return res;
  // }
  //
  // Future<Object> login({
  //   required String email,
  //   required String password,
  // }) async {
  //   // 64acf0b34d339908ee2e1ec6
  //
  //   appController.loginLoader.value = true;
  //   var dataObj = {
  //     "email": "$email",
  //     "password": "$password",
  //   };
  //
  //   print(dataObj);
  //   String res = '';
  //   var response =
  //       await DataService().genericDioPostCall('auth/login', data: dataObj);
  //   AuthServices().login(email: email, password: password);
  //   if (response!.statusCode! <= 201) {
  //     res = 'OK';
  //     var response1 = LoginModel.fromJson(response.data);
  //     final SharedPreferences prefs = await SharedPreferences.getInstance();
  //     await prefs.setString("jwtToken", "${response1.token!.accessToken}");
  //     // await prefs.setString("userName", "${response1.user?.name.toString()}");
  //     await prefs.setString("id", "${response1.user?.id.toString()}");
  //     await prefs.setString("userName", "${response1.user?.name.toString()}");
  //     var token = await prefs.get('jwtToken');
  //
  //     // appController.authToken.value=response1.token!.accessToken!;
  //     print(token);
  //     Get.to(() => AllChats());
  //
  //     appController.loginLoader.value = false;
  //   } else {
  //     appController.loginLoader.value = false;
  //   }
  //   appController.loginLoader.value = false;
  //
  //   return res;
  // }
  //
  // Future<Object> uploadMedia({
  //   required String fileName,
  //   required File file,
  // }) async {
  //   appController.uploadMediaLoader.value = true;
  //
  //   print(file);
  //   String res = '';
  //
  //   Response? response1 = await DataService()
  //       .uploadImage(file: file, api: "media-upload/mediaFiles/uploadMedia");
  //   print('Resp ===> ${response1.data}');
  //   if (response1!.statusCode! <= 201) {
  //     appController.uploadMediaLoader.value = false;
  //
  //     res = 'OK';
  //     showToast("upload media successfully");
  //
  //     // appController.updatePhoneNumberLoader.value = false;
  //   } else {
  //     appController.uploadMediaLoader.value = false;
  //     // showTo/data/user/0/com.example.chat_app/cache/file_picker/IMG_20230801_150514.jpgast("uploading media  failed");
  //   }
  //   appController.uploadMediaLoader.value = true;
  //
  //   return res;
  // }
}
