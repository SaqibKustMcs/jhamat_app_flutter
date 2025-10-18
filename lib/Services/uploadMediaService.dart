import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:get/get.dart' as Getx;
import 'dart:io';

import '../Controller/appControllers.dart';
import 'dataService.dart';

class UploadMediaService {
  static Stopwatch sw = Stopwatch();
  static String serviceName = 'UploadMediaService';
  final appController = Getx.Get.find<AppController>();

  Future<String> uploadMediaFile(
      BuildContext context, String folderName, File? file, String type) async {
    var path = file!.path;
    // appController.uploadMediaLoader.value = true;
    if (file.path.contains("heic") ||
        file.path.contains("HEIC") ||
        file.path.contains("heif") ||
        file.path.contains("HEIF")) {
      // path = (await HeicToJpg.convert(file.path))!;
      file = File(path);
    }
    if (type == 'image' || type == "Image") {
      File rotatedImage =
          await FlutterExifRotation.rotateImage(path: file.path);
      file = rotatedImage;
    }
    return callUploadMedia(context, folderName, file);
  }

  Future<String> callUploadMedia(
      BuildContext context, String folderName, File file) async {
    Response response = await DataService()
        .uploadImage(file: file, api: 'media-upload/mediaFiles/${folderName}');
    String res = response.data['url'];
    // appController.imageUrl.value = res;
    print(res);
    // appController.uploadMediaLoader.value = false;

    return res;
  }
}
