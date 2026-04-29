import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:cloth_shop_flutter/Constants/colors.dart';
import 'package:cloth_shop_flutter/View/Widgets/voiceMessage/src/helpers/utils.dart';
import 'package:flutter/material.dart';
// ignore: library_prefixes
import 'package:just_audio/just_audio.dart' as jsAudio;

import './helpers/widgets.dart';
import './noises.dart';
import 'contact_noises.dart';
import 'helpers/colors.dart';

/// This is the main widget.
// ignore: must_be_immutable
class VoiceMessage extends StatefulWidget {
  VoiceMessage({
    Key? key,
    required this.me,
    this.audioSrc,
    this.audioFile,
    this.duration,
    this.formatDuration,
    this.showDuration = false,
    this.waveForm,
    this.noiseCount = 27,
    this.meBgColor = AppColors.pink,
    this.contactBgColor = const Color(0xffffffff),
    this.contactFgColor = AppColors.pink,
    this.contactCircleColor = Colors.red,
    this.mePlayIconColor = Colors.black,
    this.contactPlayIconColor = Colors.black26,
    this.radius = 12,
    this.contactPlayIconBgColor = Colors.grey,
    this.meFgColor = const Color(0xffffffff),
    this.played = false,
    this.onPlay,
  }) : super(key: key);

  final String? audioSrc;
  Future<File>? audioFile;
  final Duration? duration;
  final bool showDuration;
  final List<double>? waveForm;
  final double radius;

  final int noiseCount;
  final Color meBgColor, meFgColor, contactBgColor, contactFgColor, contactCircleColor, mePlayIconColor, contactPlayIconColor, contactPlayIconBgColor;
  final bool played, me;
  Function()? onPlay;
  String Function(Duration duration)? formatDuration;

  @override
  // ignore: library_private_types_in_public_api
  _VoiceMessageState createState() => _VoiceMessageState();
}

class _VoiceMessageState extends State<VoiceMessage> with SingleTickerProviderStateMixin {
  late StreamSubscription stream;
  final AudioPlayer _player = AudioPlayer();
  final double maxNoiseHeight = 6.w(), noiseWidth = 28.5.w();
  Duration? _audioDuration;
  double maxDurationForSlider = .0000001;
  bool _isPlaying = false, x2 = false, _audioConfigurationDone = false;
  int duration = 00;
  String _remainingTime = '';
  AnimationController? _controller;

  @override
  void initState() {
    widget.formatDuration ??= (Duration duration) {
      return duration.toString().substring(2, 11);
    };

    _setDuration();
    super.initState();
    stream = _player.onPlayerStateChanged.listen((event) {
      switch (event) {
        case PlayerState.stopped:
          break;
        case PlayerState.playing:
          setState(() => _isPlaying = true);
          break;
        case PlayerState.paused:
          setState(() => _isPlaying = false);
          break;
        case PlayerState.completed:
          _player.seek(const Duration(milliseconds: 0));
          setState(() {
            duration = _audioDuration!.inMilliseconds;
            _remainingTime = widget.formatDuration!(_audioDuration!);
          });
          break;
        default:
          break;
      }
    });
    _player.onPositionChanged.listen((Duration p) => setState(() => _remainingTime = p.toString().substring(2, 11)));
  }

  @override
  Widget build(BuildContext context) => _sizerChild(context);

  Container _sizerChild(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: .8.w()),
    constraints: BoxConstraints(maxWidth: 100.w() * .8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(widget.radius),
        bottomLeft: widget.me ? Radius.circular(widget.radius) : const Radius.circular(4),
        bottomRight: !widget.me ? Radius.circular(widget.radius) : const Radius.circular(4),
        topRight: Radius.circular(widget.radius),
      ),
      color: widget.me ? widget.meBgColor : widget.contactBgColor,
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w(), vertical: 2.0.w()),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          _playButton(context),
          SizedBox(width: 5.w()),
          Padding(padding: const EdgeInsets.only(top: 12.0), child: _durationWithNoise(context)),
          SizedBox(width: 4.2.w()),
          Text(
            "24s",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, fontFamily: "Nunito Sans", fontWeight: FontWeight.w400, color: grey3.value),
          ),

          /// x2 button will be added here.
          // _speed(context),
        ],
      ),
    ),
  );

  Widget _playButton(BuildContext context) => InkWell(
    child: Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.me ? widget.meFgColor : widget.contactPlayIconBgColor,
        border: Border.all(width: 1, color: lightGrey.value),
      ),
      width: 10.w(),
      height: 10.w(),
      child: InkWell(
        onTap: () => !_audioConfigurationDone ? null : _changePlayingStatus(),
        child: !_audioConfigurationDone
            ? Container(
                padding: const EdgeInsets.all(8),
                width: 10,
                height: 0,
                decoration: BoxDecoration(),
                child: CircularProgressIndicator(strokeWidth: 10, color: widget.me ? widget.meFgColor : widget.contactFgColor),
              )
            : Icon(
                _isPlaying ? Icons.pause : Icons.play_arrow,
                color: darkGrey.value,
                // widget.me
                //     ? widget.mePlayIconColor
                //     : widget.contactPlayIconColor,
                size: 5.w(),
              ),
      ),
    ),
  );

  Widget _durationWithNoise(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _noise(context),
      SizedBox(height: .3.w()),
      Row(
        children: [
          /// show played badge
          if (!widget.played) Widgets.circle(context, 1.5.w(), widget.me ? widget.meFgColor : widget.contactCircleColor),

          /// show duration
          if (widget.showDuration)
            Padding(
              padding: EdgeInsets.only(left: 1.2.w()),
              child: Text(widget.formatDuration!(widget.duration!), style: TextStyle(fontSize: 10, color: widget.me ? widget.meFgColor : widget.contactFgColor)),
            ),
          SizedBox(width: 1.5.w()),
          SizedBox(
            width: 50,
            child: Text(_remainingTime, style: TextStyle(fontSize: 10, color: widget.me ? widget.meFgColor : widget.contactFgColor)),
          ),
        ],
      ),
    ],
  );

  /// Noise widget of audio.
  Widget _noise(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final newTHeme = theme.copyWith(
      // primaryColor: Colors.red,
      sliderTheme: SliderThemeData(trackShape: CustomTrackShape(), thumbShape: SliderComponentShape.noThumb, minThumbSeparation: 0),
    );

    ///
    return Theme(
      data: newTHeme,
      child: SizedBox(
        height: 6.5.w(),
        width: noiseWidth,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            widget.me ? const Noises() : const ContactNoise(),
            if (_audioConfigurationDone)
              AnimatedBuilder(
                animation: CurvedAnimation(parent: _controller!, curve: Curves.ease),
                builder: (context, child) {
                  return Positioned(
                    left: _controller!.value,
                    child: Container(width: noiseWidth, height: 6.w(), color: widget.me ? widget.meBgColor.withOpacity(.4) : widget.contactBgColor.withOpacity(.35)),
                  );
                },
              ),
            Opacity(
              opacity: .0,
              child: Container(
                width: noiseWidth,
                color: Colors.amber.withOpacity(0),
                child: Slider(min: 0.0, max: maxDurationForSlider, onChangeStart: (__) => _stopPlaying(), onChanged: (_) => _onChangeSlider(x2 as double), value: duration + .0),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // _speed(BuildContext context) => InkWell(
  //       onTap: () => _toggle2x(),
  //       child: Container(
  //         alignment: Alignment.center,
  //         padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.6.w),
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(2.8.w),
  //           color: widget.meFgColor.withOpacity(.28),
  //         ),
  //         width: 9.8.w,
  //         child: Text(
  //           !x2 ? '1X' : '2X',
  //           style: TextStyle(fontSize: 9.8, color: widget.meFgColor),
  //         ),
  //       ),
  //     );

  void _startPlaying() async {
    try {
      if (widget.audioFile != null) {
        final path = (await widget.audioFile!).path;
        debugPrint("> _startPlaying path $path");
        await _player.play(DeviceFileSource(path));
      } else if (widget.audioSrc != null && widget.audioSrc!.isNotEmpty) {
        if (widget.audioSrc!.startsWith('http')) {
          await _player.play(UrlSource(widget.audioSrc!));
        } else {
          await _player.play(DeviceFileSource(widget.audioSrc!));
        }
      } else {
        debugPrint('> _startPlaying failed: no audio source available');
        return;
      }
      _controller?.forward();
    } catch (e) {
      debugPrint('> _startPlaying error: $e');
    }
  }

  _stopPlaying() async {
    await _player.pause();
    _controller!.stop();
  }

  void _setDuration() async {
    try {
      if (widget.duration != null) {
        _audioDuration = widget.duration;
      } else if (widget.audioFile != null) {
        final path = (await widget.audioFile!).path;
        final probePlayer = jsAudio.AudioPlayer();
        _audioDuration = await probePlayer.setFilePath(path);
        await probePlayer.dispose();
      } else if (widget.audioSrc != null && widget.audioSrc!.isNotEmpty) {
        final probePlayer = jsAudio.AudioPlayer();
        if (widget.audioSrc!.startsWith('http')) {
          _audioDuration = await probePlayer.setUrl(widget.audioSrc!);
        } else {
          _audioDuration = await probePlayer.setFilePath(widget.audioSrc!);
        }
        await probePlayer.dispose();
      }
    } catch (e) {
      debugPrint('> _setDuration error: $e');
    }

    _audioDuration ??= const Duration(seconds: 1);
    duration = _audioDuration!.inMilliseconds;
    maxDurationForSlider = duration + .0;

    ///
    _controller = AnimationController(vsync: this, lowerBound: 0, upperBound: noiseWidth, duration: _audioDuration);

    ///
    _controller!.addListener(() {
      if (_controller!.isCompleted) {
        _controller!.reset();
        _isPlaying = false;
        x2 = false;
        setState(() {});
      }
    });
    _setAnimationConfiguration(_audioDuration!);
  }

  void _setAnimationConfiguration(Duration audioDuration) async {
    setState(() {
      _remainingTime = widget.formatDuration!(audioDuration);
    });
    debugPrint("_setAnimationConfiguration $_remainingTime");
    _completeAnimationConfiguration();
  }

  void _completeAnimationConfiguration() => setState(() => _audioConfigurationDone = true);

  // void _toggle2x() {
  //   x2 = !x2;
  //   _controller!.duration = Duration(seconds: x2 ? duration ~/ 2 : duration);
  //   if (_controller!.isAnimating) _controller!.forward();
  //   _player.setPlaybackRate(x2 ? 2 : 1);
  //   setState(() {});
  // }

  void _changePlayingStatus() async {
    if (widget.onPlay != null) widget.onPlay!();
    _isPlaying ? _stopPlaying() : _startPlaying();
    setState(() => _isPlaying = !_isPlaying);
  }

  @override
  void dispose() {
    stream.cancel();
    _player.dispose();
    _controller?.dispose();
    super.dispose();
  }

  ///
  _onChangeSlider(double d) async {
    if (_isPlaying) _changePlayingStatus();
    duration = d.round();
    _controller?.value = (noiseWidth) * duration / maxDurationForSlider;
    _remainingTime = widget.formatDuration!(_audioDuration!);
    await _player.seek(Duration(milliseconds: duration));
    setState(() {});
  }
}

///
class CustomTrackShape extends RoundedRectSliderTrackShape {
  ///
  @override
  Rect getPreferredRect({required RenderBox parentBox, Offset offset = Offset.zero, required SliderThemeData sliderTheme, bool isEnabled = false, bool isDiscrete = false}) {
    const double trackHeight = 10;
    final double trackLeft = offset.dx, trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }
}
