import 'package:cloth_shop_flutter/Controller/appControllers.dart';
import 'package:cloth_shop_flutter/Services/dataService.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart' as Getx;
import 'package:heif_converter/heif_converter.dart';
import 'dart:io';

import 'dart:async';

class UploadMediaService {
  static Stopwatch sw = Stopwatch();
  final appController = Getx.Get.find<AppController>();

  Future<String> uploadMediaFile(BuildContext context, String folderName, File? file, String type) async {
    String? path = file!.path;
    if (file.path.contains("heic") || file.path.contains("HEIC") || file.path.contains("heif") || file.path.contains("HEIF")) {
      path = await HeifConverter.convert(file!.path, format: 'png');

      // path = (await HeicToJpg.convert(file.path))!;
      file = File(path!);
    }
    if (type == 'image' || type == "Image") {
      // File rotatedImage = await FlutterExifRotation.rotateImage(path: file.path);
      // file = rotatedImage;
    }

    return callUploadMedia(context, folderName, file);
  }

  Future<String> callUploadMedia(BuildContext context, String folderName, File file) async {
    // appController.uploadMediaLoader.value = true;

    Response? response = await DataService().uploadImage(api: '/media-upload/mediaFiles/Images', file: file);
    print("response $response");

    String res = response?.data['url'];
    print("image url $res");
    // appController.uploadMediaLoader.value = false;
    // appController.imageUrl.value= response.data['url'];

    return res;
  }
}
