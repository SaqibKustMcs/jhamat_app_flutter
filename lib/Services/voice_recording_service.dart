import 'dart:async';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'dart:io' show Directory, File, Platform;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';

class VoiceRecordingService extends GetxController {
  static VoiceRecordingService get instance => Get.find<VoiceRecordingService>();

  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();

  // Observable states
  final RxBool isRecording = false.obs;
  final RxBool isPaused = false.obs;
  final RxDouble recordingDuration = 0.0.obs;
  final RxString recordingPath = ''.obs;
  final RxBool hasPermission = false.obs;

  Timer? _recordingTimer;
  String? _currentRecordingPath;

  @override
  void onInit() {
    super.onInit();
    _checkPermissions();
    _initializeRecorder();
  }

  @override
  void onClose() {
    stopRecording();
    _audioRecorder.closeRecorder();
    super.onClose();
  }

  Future<void> _initializeRecorder() async {
    await _audioRecorder.openRecorder();
    await _checkSupportedCodecs();
  }

  /// Check which codecs are supported on this device
  Future<void> _checkSupportedCodecs() async {
    try {
      List<Codec> codecsToCheck = [
        Codec.pcm16,
        Codec.aacADTS,
        Codec.opusOGG,
        Codec.opusCAF,
        Codec.flac,
        Codec.mp3,
      ];

      print('🎤 Checking supported codecs...');
      List<Codec> supportedCodecs = [];
      for (Codec codec in codecsToCheck) {
        try {
          bool isSupported = await _audioRecorder.isEncoderSupported(codec);
          print('${isSupported ? '✅' : '❌'} $codec: ${isSupported ? 'Supported' : 'Not supported'}');
          if (isSupported) {
            supportedCodecs.add(codec);
          }
        } catch (e) {
          print('❌ $codec: Error checking support - $e');
        }
      }
      
      print('🎤 Total supported codecs: ${supportedCodecs.length}');
      if (supportedCodecs.isEmpty) {
        print('⚠️ No codecs supported - this might be an emulator or device without audio recording capabilities');
      }
    } catch (e) {
      print('❌ Error checking codec support: $e');
    }
  }

  /// Check if device has microphone capability
  Future<bool> hasMicrophone() async {
    try {
      // Try to check if we can access the microphone
      final status = await Permission.microphone.status;
      if (status.isGranted) {
        // Try to open the recorder to test microphone access
        await _audioRecorder.openRecorder();
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Error checking microphone: $e');
      return false;
    }
  }

  /// Check and request microphone permissions
  Future<bool> _checkPermissions() async {
    try {
      final status = await Permission.microphone.status;
      print('🎤 Current microphone permission status: $status');

      if (status.isGranted) {
        hasPermission.value = true;
        print('✅ Microphone permission already granted');
        return true;
      } else if (status.isDenied) {
        print('🔐 Requesting microphone permission...');
        final result = await Permission.microphone.request();
        hasPermission.value = result.isGranted;
        
        if (result.isGranted) {
          print('✅ Microphone permission granted');
          return true;
        } else {
          print('❌ Microphone permission denied');
          controllerToast(
            'Permission Required',
            'Microphone permission is required for voice messages.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange.shade400,
            colorText: Colors.white,
            margin: const EdgeInsets.all(10),
          );
          return false;
        }
      } else if (status.isPermanentlyDenied) {
        hasPermission.value = false;
        print('❌ Microphone permission permanently denied');
        controllerToast(
          'Permission Required',
          'Microphone permission is permanently denied. Please enable it in app settings.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: Duration(seconds: 5),
        );
        return false;
      } else if (status.isRestricted) {
        hasPermission.value = false;
        print('❌ Microphone permission restricted');
        controllerToast(
          'Permission Restricted',
          'Microphone access is restricted on this device.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
        );
        return false;
      }
      
      return false;
    } catch (e) {
      print('❌ Error checking microphone permission: $e');
      hasPermission.value = false;
      controllerToast(
        'Permission Error',
        'Failed to check microphone permission: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
      );
      return false;
    }
  }

  /// Start voice recording
  Future<bool> startRecording() async {
    try {
      // Always check permissions before starting recording
      final hasPermissionResult = await _checkPermissions();
      if (!hasPermissionResult) {
        print('❌ Cannot start recording: No microphone permission');
        return false;
      }

      if (isRecording.value) {
        return false;
      }

      // Get temporary directory for recording
      final directory = await getTemporaryDirectory();

      // Android: default unnamed codec often writes container/format that does not match `.wav`
      // and remote playback can fail. Prefer AAC (.m4a) which MediaPlayer/ExoPlayer handle reliably.
      bool recordingStarted = false;

      if (Platform.isAndroid) {
        final base = 'voice_${DateTime.now().millisecondsSinceEpoch}';
        final tries = <List<Object>>[
          ['${directory.path}/$base.m4a', Codec.aacMP4],
          ['${directory.path}/${base}_aac.aac', Codec.aacADTS],
          ['${directory.path}/${base}_pcm.wav', Codec.pcm16],
        ];
        for (final t in tries) {
          final path = t[0] as String;
          final codec = t[1] as Codec;
          try {
            print('🎤 Android: trying $codec -> $path');
            _currentRecordingPath = path;
            await _audioRecorder.startRecorder(
              toFile: _currentRecordingPath!,
              codec: codec,
              bitRate: 128000,
              sampleRate: 44100,
            );
            recordingStarted = true;
            print('✅ Android recording started with $codec');
            break;
          } catch (e) {
            print('❌ Android codec $codec failed: $e');
          }
        }
      }

      if (!recordingStarted) {
        final fileName = 'voice_${DateTime.now().millisecondsSinceEpoch}.wav';
        _currentRecordingPath = '${directory.path}/$fileName';

        try {
          print('🎤 Trying default recording (no specific codec)...');
          await _audioRecorder.startRecorder(
            toFile: _currentRecordingPath!,
          );
          recordingStarted = true;
          print('✅ Recording started successfully with default settings');
        } catch (e) {
          print('❌ Default recording failed: $e');

          final codecsToTry = [
            Codec.pcm16,
            Codec.aacADTS,
            Codec.opusOGG,
            Codec.opusCAF,
            Codec.flac,
            Codec.mp3,
          ];

          for (final codec in codecsToTry) {
            try {
              print('🎤 Trying codec: $codec');
              await _audioRecorder.startRecorder(
                toFile: _currentRecordingPath!,
                codec: codec,
                bitRate: 128000,
                sampleRate: 44100,
              );
              recordingStarted = true;
              print('✅ Recording started successfully with codec: $codec');
              break;
            } catch (err) {
              print('❌ Codec $codec failed: $err');
            }
          }
        }
      }

      if (!recordingStarted) {
        print('❌ All recording methods failed - device may not support audio recording');
        controllerToast(
          'Recording Not Supported',
          'Your device does not support audio recording. This might be an emulator or device without microphone support.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade400,
          colorText: Colors.white,
          margin: const EdgeInsets.all(10),
          duration: Duration(seconds: 5),
        );
        throw Exception('No supported audio recording method found on this device');
      }

      isRecording.value = true;
      isPaused.value = false;
      recordingDuration.value = 0.0;
      recordingPath.value = _currentRecordingPath!;

      // Start timer for recording duration
      _startRecordingTimer();

      // Add a small delay to ensure recording is properly started
      await Future.delayed(Duration(milliseconds: 100));

      print('🎤 Started recording: $_currentRecordingPath');
      print('🎤 Recording state: isRecording=${isRecording.value}, isPaused=${isPaused.value}');
      print('🎤 Recording duration: ${recordingDuration.value}');
      return true;
    } catch (e) {
      print('❌ Error starting recording: $e');
      isRecording.value = false;
      return false;
    }
  }

  /// Pause voice recording
  Future<void> pauseRecording() async {
    try {
      if (!isRecording.value || isPaused.value) return;

      await _audioRecorder.pauseRecorder();
      isPaused.value = true;
      _recordingTimer?.cancel();

      print('⏸️ Recording paused');
    } catch (e) {
      print('❌ Error pausing recording: $e');
    }
  }

  /// Resume voice recording
  Future<void> resumeRecording() async {
    try {
      if (!isRecording.value || !isPaused.value) return;

      await _audioRecorder.resumeRecorder();
      isPaused.value = false;
      _startRecordingTimer();

      print('▶️ Recording resumed');
    } catch (e) {
      print('❌ Error resuming recording: $e');
    }
  }

  /// Stop voice recording and return the file path
  Future<String?> stopRecording() async {
    try {
      print('⏹️ stopRecording called - isRecording: ${isRecording.value}');
      if (!isRecording.value) {
        print('⏹️ Not recording, returning null');
        return null;
      }

      print('⏹️ Stopping recorder...');
      await _audioRecorder.stopRecorder();
      _recordingTimer?.cancel();

      final path = _currentRecordingPath;

      // Reset states
      isRecording.value = false;
      isPaused.value = false;
      recordingDuration.value = 0.0;
      _currentRecordingPath = null;

      print('⏹️ Recording stopped: $path');
      return path;
    } catch (e) {
      print('❌ Error stopping recording: $e');
      isRecording.value = false;
      isPaused.value = false;
      return null;
    }
  }

  /// Cancel current recording
  Future<void> cancelRecording() async {
    try {
      print('❌ cancelRecording called - isRecording: ${isRecording.value}');
      if (!isRecording.value) {
        print('❌ Not recording, nothing to cancel');
        return;
      }

      print('❌ Cancelling recording...');
      await _audioRecorder.stopRecorder();
      _recordingTimer?.cancel();

      // Delete the recording file if it exists
      if (_currentRecordingPath != null && File(_currentRecordingPath!).existsSync()) {
        await File(_currentRecordingPath!).delete();
      }

      // Reset states
      isRecording.value = false;
      isPaused.value = false;
      recordingDuration.value = 0.0;
      recordingPath.value = '';
      _currentRecordingPath = null;

      print('❌ Recording cancelled');
    } catch (e) {
      print('❌ Error cancelling recording: $e');
    }
  }

  /// Start timer for recording duration
  void _startRecordingTimer() {
    print('⏰ Starting recording timer...');
    _recordingTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (isRecording.value && !isPaused.value) {
        recordingDuration.value += 0.1;
        // Print duration every second for debugging
        if (recordingDuration.value % 1.0 < 0.1) {
          print('⏰ Recording duration: ${recordingDuration.value.toStringAsFixed(1)}s');
        }
      } else {
        print('⏰ Timer running but recording state: isRecording=${isRecording.value}, isPaused=${isPaused.value}');
      }
    });
  }

  /// Get formatted recording duration
  String getFormattedDuration() {
    final duration = recordingDuration.value;
    final minutes = (duration / 60).floor();
    final seconds = (duration % 60).floor();
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Check if recording file exists and is valid
  bool isRecordingValid() {
    if (_currentRecordingPath == null) return false;
    final file = File(_currentRecordingPath!);
    return file.existsSync() && file.lengthSync() > 0;
  }

  /// Get recording file size in bytes
  int getRecordingFileSize() {
    if (_currentRecordingPath == null) return 0;
    final file = File(_currentRecordingPath!);
    return file.existsSync() ? file.lengthSync() : 0;
  }

  /// Get recording file size in MB
  double getRecordingFileSizeMB() {
    return getRecordingFileSize() / (1024 * 1024);
  }

  /// Delete the current recording file
  Future<bool> deleteCurrentRecording() async {
    try {
      if (_currentRecordingPath != null && File(_currentRecordingPath!).existsSync()) {
        await File(_currentRecordingPath!).delete();
        print('🗑️ Recording file deleted: $_currentRecordingPath');
        
        // Reset states
        _currentRecordingPath = null;
        recordingPath.value = '';
        recordingDuration.value = 0.0;
        
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Error deleting recording file: $e');
      return false;
    }
  }

  /// Delete a specific recording file by path
  Future<bool> deleteRecordingFile(String filePath) async {
    try {
      if (File(filePath).existsSync()) {
        await File(filePath).delete();
        print('🗑️ Recording file deleted: $filePath');
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Error deleting recording file: $e');
      return false;
    }
  }
}
