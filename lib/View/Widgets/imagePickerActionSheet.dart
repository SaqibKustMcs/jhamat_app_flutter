import 'dart:typed_data';

import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/Services/utilServices.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

import 'dart:io';
// import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImagePickerActionSheet {
  Function? onCompletion;
  bool? isFromSingleTv;

  ImagePickerActionSheet({this.onCompletion, this.isFromSingleTv});

  File? _image;
  File? _video;
  final picker = ImagePicker();

  showImagePickerActionSheet(context) {
    showModalBottomSheet(
      backgroundColor: primaryBackgroundColor.value,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topRight: Radius.circular(15), topLeft: Radius.circular(15)),
      ),
      builder: (BuildContext bc) {
        return SafeArea(
          child: Container(
            child: new Wrap(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.all(Radius.circular(30)),
                      child: Container(color: Colors.grey, height: 6, width: 60),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Center(
                    child: Text('Choose', style: TextStyle(color: headingColor.value, fontSize: 20.0)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: new ListTile(
                    leading: new Icon(Icons.photo_outlined, size: 30.0, color: Colors.grey),
                    title: new Text('Gallery', style: TextStyle(color: headingColor.value, fontSize: 22.0)),
                    onTap: () {
                      imgFromGallery(context);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: new ListTile(
                    leading: new Icon(Icons.photo_camera_outlined, size: 30.0, color: Colors.grey),
                    title: new Text('Camera', style: TextStyle(color: headingColor.value, fontSize: 22.0)),
                    onTap: () {
                      imgFromCamera(context);
                      Navigator.of(context).pop();
                    },
                  ),
                ),
                SizedBox(height: 100.0),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<bool> checkCameraPermissionsIOS(BuildContext context) async {
    print('Checking iOS camera permissions...');
    if (Platform.isIOS) {
      // Request camera permission
      var cameraStatus = await Permission.camera.request();
      print('Camera permission status: $cameraStatus');

      // Request photos permission
      var photosStatus = await Permission.photos.request();
      print('Photos permission status: $photosStatus');

      // Request microphone permission (for video recording)
      var microphoneStatus = await Permission.microphone.request();
      print('Microphone permission status: $microphoneStatus');

      // Check if permissions are permanently denied
      if (await Permission.camera.isPermanentlyDenied || await Permission.photos.isPermanentlyDenied) {
        showGeneralDialog(
          transitionBuilder: (context, a1, a2, widget) {
            return Transform.scale(
              scale: a1.value,
              child: Opacity(
                opacity: a1.value,
                child: AlertDialog(
                  shape: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(16.0)),
                  title: Text('Permission Required'),
                  content: Text('Camera and photo library access is required to select or take photos. Please enable these permissions in Settings.'),
                  actions: <Widget>[
                    TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
                    TextButton(
                      child: Text('Open Settings'),
                      onPressed: () {
                        Navigator.pop(context);
                        openAppSettings();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          transitionDuration: Duration(milliseconds: 200),
          barrierDismissible: true,
          barrierLabel: '',
          context: context,
          pageBuilder: (context, animation1, animation2) {
            return Text('data');
          },
        );
        return false;
      }

      // Check if permissions are denied but not permanently
      if (await Permission.camera.isDenied || await Permission.photos.isDenied) {
        print('Permissions denied, requesting again...');
        return false;
      }
    }

    // Return true if camera is granted and photos are either granted or limited
    bool cameraGranted = await Permission.camera.isGranted;
    bool photosGranted = await Permission.photos.isGranted || await Permission.photos.isLimited;

    print('Final permission check - Camera: $cameraGranted, Photos: $photosGranted');
    return cameraGranted && photosGranted;
  }

  Future<bool> checkCameraPermissions(BuildContext context) async {
    final androidInfo = await DeviceInfoPlugin().androidInfo;
    if (Platform.isIOS) {
      await Permission.camera.request();
      await Permission.photos.request();
      await Permission.microphone.request();
    }
    if (Platform.isAndroid && await Permission.camera.isGranted && (androidInfo.version.sdkInt <= 32 ? await Permission.storage.isGranted : await Permission.photos.isGranted)) {
    } else if ((Platform.isIOS &&
        await Permission.camera.isGranted &&
        (androidInfo.version.sdkInt <= 32 ? await Permission.storage.isGranted : await Permission.photos.isGranted) &&
        (await Permission.photos.isGranted || await Permission.photos.isLimited))) {
    } else if (await Permission.camera.isPermanentlyDenied ||
        (androidInfo.version.sdkInt <= 32 ? await Permission.storage.isPermanentlyDenied : await Permission.photos.isPermanentlyDenied)) {
      showGeneralDialog(
        transitionBuilder: (context, a1, a2, widget) {
          return Transform.scale(
            scale: a1.value,
            child: Opacity(
              opacity: a1.value,
              child: AlertDialog(
                shape: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(16.0)),
                title: Text('Gallery'),
                content: Text('Please provide camera and storage permission to continue'),
                actions: <Widget>[
                  TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
                  TextButton(
                    child: Text('Open'),
                    onPressed: () {
                      Navigator.pop(context);
                      openAppSettings();
                    },
                  ),
                ],
              ),
            ),
          );
        },
        transitionDuration: Duration(milliseconds: 200),
        barrierDismissible: true,
        barrierLabel: '',
        context: context,
        pageBuilder: (context, animation1, animation2) {
          return Text('data');
        },
      );
    } else {
      if (Platform.isIOS) {
        showGeneralDialog(
          transitionBuilder: (context, a1, a2, widget) {
            return Transform.scale(
              scale: a1.value,
              child: Opacity(
                opacity: a1.value,
                child: AlertDialog(
                  shape: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(16.0)),
                  title: Text('Gallery'),
                  content: Text('Please provide camera and storage permission to continue'),
                  actions: <Widget>[
                    TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
                    TextButton(
                      child: Text('Open'),
                      onPressed: () {
                        Navigator.pop(context);
                        openAppSettings();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
          transitionDuration: Duration(milliseconds: 200),
          barrierDismissible: true,
          barrierLabel: '',
          context: context,
          pageBuilder: (context, animation1, animation2) {
            return Text('data');
          },
        );
      } else {
        await Permission.camera.request();

        if (androidInfo.version.sdkInt <= 32) {
          await Permission.storage.request();
        } else {
          await Permission.photos.request();
        }
      }
    }
    if (Platform.isIOS && (await Permission.photos.isDenied || await Permission.photos.isPermanentlyDenied)) {
      return await Permission.camera.isGranted && await Permission.storage.isGranted && await Permission.photos.isGranted;
    } else {
      if (androidInfo.version.sdkInt <= 32) {
        return await Permission.camera.isGranted && await Permission.storage.isGranted;
      } else {
        return await Permission.camera.isGranted && await Permission.photos.isGranted;
      }
    }
  }

  Future<bool> showMicrophonePermissionDialogue(BuildContext context) async {
    if (Platform.isIOS) {
      await Permission.microphone.request();
    }
    if ((Platform.isIOS && await Permission.microphone.isGranted)) {
    } else if (Platform.isIOS) {
      showGeneralDialog(
        transitionBuilder: (context, a1, a2, widget) {
          return Transform.scale(
            scale: a1.value,
            child: Opacity(
              opacity: a1.value,
              child: AlertDialog(
                shape: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(16.0)),
                title: Text('Microphone'),
                content: Text('Please provide microphone permission to continue'),
                actions: <Widget>[
                  TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
                  TextButton(
                    child: Text('Open'),
                    onPressed: () {
                      Navigator.pop(context);
                      openAppSettings();
                    },
                  ),
                ],
              ),
            ),
          );
        },
        transitionDuration: Duration(milliseconds: 200),
        barrierDismissible: true,
        barrierLabel: '',
        context: context,
        pageBuilder: (context, animation1, animation2) {
          return Text('data');
        },
      );
    }
    return Platform.isIOS ? await Permission.microphone.isGranted : true;
  }

  Future<bool> showLimitedPhotosPermissionDialogue(BuildContext context) async {
    if (Platform.isIOS) {
      await Permission.photos.request();
    }
    if (Platform.isIOS && await Permission.photos.isLimited) {
      showGeneralDialog(
        transitionBuilder: (context, a1, a2, widget) {
          return Transform.scale(
            scale: a1.value,
            child: Opacity(
              opacity: a1.value,
              child: AlertDialog(
                shape: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.circular(16.0)),
                title: Text('Limited Access'),
                content: Text('Please allow access to all files'),
                actions: <Widget>[
                  TextButton(child: Text('Cancel'), onPressed: () => Navigator.pop(context)),
                  TextButton(
                    child: Text('Open'),
                    onPressed: () {
                      Navigator.pop(context);
                      openAppSettings();
                    },
                  ),
                ],
              ),
            ),
          );
        },
        transitionDuration: Duration(milliseconds: 200),
        barrierDismissible: true,
        barrierLabel: '',
        context: context,
        pageBuilder: (context, animation1, animation2) {
          return Text('data');
        },
      );
    }
    return await Permission.photos.isGranted;
  }

  Future imgFromCamera(BuildContext context) async {
    try {
      if (Platform.isAndroid) {
        if (await checkCameraPermissions(context)) {
          final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1920, maxHeight: 1920, imageQuality: 85);
          if (pickedFile != null) {
            File originalFile = File(pickedFile.path);
            // Resize the image
            File resizedFile = await resizeImage(originalFile);
            this.onCompletion!(resizedFile);
          } else {
            this.onCompletion!('No file selected.');
          }
        } else {
          print('Android camera permissions not granted');
        }
      } else {
        // iOS camera access
        bool hasPermissions = await checkCameraPermissionsIOS(context);
        if (hasPermissions) {
          final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1920, maxHeight: 1920, imageQuality: 85);
          if (pickedFile != null) {
            File originalFile = File(pickedFile.path);
            // Resize the image
            File resizedFile = await resizeImage(originalFile);
            this.onCompletion!(resizedFile);
          } else {
            this.onCompletion!('No file selected.');
          }
        } else {
          print('iOS camera permissions not granted');
        }
      }
    } catch (e) {
      print('Error taking photo with camera: $e');
      UtilService().showToast('Failed to access camera', color: Color(0xFFA90000));
    }
  }

  Future<File> resizeImage(File file) async {
    final bytes = await file.readAsBytes();
    img.Image? image = img.decodeImage(bytes);
    if (image == null) return file;

    // Resize to width of 800px while maintaining aspect ratio
    final resized = img.copyResize(image, width: 800);

    // Encode resized image as JPEG with quality 80
    final resizedBytes = img.encodeJpg(resized, quality: 80);

    // Create new file in temp directory with unique timestamp
    final tempDir = await getTemporaryDirectory();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final resizedFile = File(p.join(tempDir.path, 'resized_${timestamp}_${p.basename(file.path)}'));

    await resizedFile.writeAsBytes(resizedBytes);

    return resizedFile;
  }

  // Future imgFromGallery(context) async {
  //   if (Platform.isAndroid) {
  //     if (await checkCameraPermissions(context)) {
  //       final ImagePicker picker = ImagePicker();
  //
  //       var pickedFile = await picker.pickImage(source: ImageSource.gallery);
  //       print("==picked==> ${pickedFile?.path}");
  //
  //       List<String> allowedExtentions = [
  //         '.apng',
  //         '.avif',
  //         '.gif',
  //         '.jpg',
  //         '.jpeg',
  //         '.jfif',
  //         '.pjpeg',
  //         '.pjp',
  //         '.png',
  //         '.svg',
  //         '.webm',
  //         '.mkv',
  //         '.flv',
  //         '.vob',
  //         '.ogg',
  //         '.ogv',
  //         '.gif',
  //         '.mov',
  //         '.wmv',
  //         '.3gp',
  //         '.mp4',
  //         '.m4p',
  //         '.m4v'
  //       ];
  //
  //       if (pickedFile != null) {
  //         var ext = p.extension(pickedFile.path);
  //         print('allowedExtentions.contains(ext) ${allowedExtentions.contains(ext)}');
  //         if (allowedExtentions.contains(ext)) {
  //           // File rotatedImage = await FlutterExifRotation.rotateImage(path: pickedFile.path);
  //           // _image = rotatedImage;
  //
  //           this.onCompletion!(pickedFile);
  //         } else {
  //           UtilService().showToast('${ext} images are not supported', color: Color(0xFFA90000));
  //           // UtilService().getDangerMsg(
  //           //     "${ext} images are not supported", context, StyledToastPosition.center);
  //           pickedFile = null;
  //           _image = null;
  //
  //           //this.onCompletion!('No file selected.');
  //         }
  //       } else {
  //         this.onCompletion!('No file selected.');
  //       }
  //     }
  //   } else {
  //     if (await checkCameraPermissionsIOS(context)) {
  //       final ImagePicker picker = ImagePicker();
  //
  //       var pickedFile = await picker.pickImage(source: ImageSource.gallery);
  //       print("==picked==> ${pickedFile?.path}");
  //
  //       List<String> allowedExtentions = [
  //         '.apng',
  //         '.avif',
  //         '.gif',
  //         '.jpg',
  //         '.jpeg',
  //         '.jfif',
  //         '.pjpeg',
  //         '.pjp',
  //         '.png',
  //         '.svg',
  //         '.webm',
  //         '.mkv',
  //         '.flv',
  //         '.vob',
  //         '.ogg',
  //         '.ogv',
  //         '.gif',
  //         '.mov',
  //         '.wmv',
  //         '.3gp',
  //         '.mp4',
  //         '.m4p',
  //         '.m4v'
  //       ];
  //
  //       if (pickedFile != null) {
  //         var ext = p.extension(pickedFile.path);
  //         print('allowedExtentions.contains(ext) ${allowedExtentions.contains(ext)}');
  //         if (allowedExtentions.contains(ext)) {
  //           // File rotatedImage = await FlutterExifRotation.rotateImage(path: pickedFile.path);
  //           // _image = rotatedImage;
  //
  //           this.onCompletion!(pickedFile);
  //         } else {
  //           UtilService().showToast('${ext} images are not supported', color: Color(0xFFA90000));
  //           // UtilService().getDangerMsg(
  //           //     "${ext} images are not supported", context, StyledToastPosition.center);
  //           pickedFile = null;
  //           _image = null;
  //
  //           //this.onCompletion!('No file selected.');
  //         }
  //       } else {
  //         this.onCompletion!('No file selected.');
  //       }
  //     }
  //   }
  // }

  Future imgFromGallery(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    XFile? pickedFile;

    try {
      if (Platform.isAndroid) {
        if (!await checkCameraPermissions(context)) {
          print('Android permissions not granted');
          return;
        }
        pickedFile = await picker.pickImage(source: ImageSource.gallery);
      } else {
        // For iOS, check permissions and handle limited access
        bool hasPermissions = await checkCameraPermissionsIOS(context);
        if (!hasPermissions) {
          print('iOS permissions not granted');
          return;
        }

        // Check if photos access is limited and show appropriate message
        if (await Permission.photos.isLimited) {
          print('Photos access is limited - user can still select photos');
        }

        pickedFile = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1920, maxHeight: 1920, imageQuality: 85);
      }
    } catch (e) {
      print('Error picking image from gallery: $e');
      UtilService().showToast('Failed to access photo library', color: Color(0xFFA90000));
      return;
    }

    if (pickedFile != null) {
      String ext = p.extension(pickedFile.path).toLowerCase();

      List<String> allowedExtentions = [
        '.apng',
        '.avif',
        '.gif',
        '.jpg',
        '.jpeg',
        '.jfif',
        '.pjpeg',
        '.pjp',
        '.png',
        '.svg',
        '.webm',
        '.mkv',
        '.flv',
        '.vob',
        '.ogg',
        '.ogv',
        '.gif',
        '.mov',
        '.wmv',
        '.3gp',
        '.mp4',
        '.m4p',
        '.m4v',
      ];
      if (!allowedExtentions.contains(ext)) {
        UtilService().showToast('$ext images are not supported', color: Color(0xFFA90000));
        this.onCompletion?.call(null);
        return;
      }

      // ✅ Resize image
      final bytes = await pickedFile.readAsBytes();
      img.Image? originalImage = img.decodeImage(bytes);
      if (originalImage == null) {
        UtilService().showToast('Failed to process image');
        return;
      }

      // Resize image (e.g. max width 800, keeping aspect ratio)
      final resized = img.copyResize(originalImage, width: 800);

      // Save resized image to a temp file
      final resizedBytes = img.encodeJpg(resized, quality: 85);
      final resizedFile = await _writeToFile(resizedBytes, ext);

      // ✅ Pass resized file to callback
      this.onCompletion?.call(XFile(resizedFile.path));
    } else {
      this.onCompletion?.call('No file selected.');
    }
  }

  Future<File> _writeToFile(Uint8List data, String ext) async {
    final tempDir = Directory.systemTemp;
    // Use timestamp to create unique filename for each image
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final tempPath = '${tempDir.path}/resized_image_$timestamp$ext';
    final file = File(tempPath);
    await file.writeAsBytes(data);
    return file;
  }
}
