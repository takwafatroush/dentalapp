import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../theme/colors.dart';
import 'home_header.dart';

/// قسم فيديو: عنوان + كارت فيديو. الضغط عليه يشغل أو يوقف.
/// العنوان ومسار الفيديو يجوا من برا، فنفس الـ component يعرض أي فيديو.
class VideoCard extends StatefulWidget {
  final String title;
  final String asset;

  const VideoCard({super.key, required this.title, required this.asset});

  @override
  State<VideoCard> createState() => _VideoCardState();
}

class _VideoCardState extends State<VideoCard> {
  late final VideoPlayerController _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.asset);
    _init();
  }

  Future<void> _init() async {
    try {
      await _controller.initialize();
      await _controller.setLooping(true);
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      // الملف ناقص أو صيغته غير مدعومة: نعرض رسالة بدل ما يتعطل التطبيق
      if (mounted) setState(() => _failed = true);
    }
  }

  void _toggle() {
    _controller.value.isPlaying ? _controller.pause() : _controller.play();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SectionHeader(title: widget.title),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: _ready ? _controller.value.aspectRatio : 16 / 9,
              child: _buildContent(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_failed) {
      return const _Placeholder(
        icon: Icons.videocam_off_outlined,
        text: 'Video not available',
      );
    }
    if (!_ready) {
      return const _Placeholder(loading: true);
    }
    return GestureDetector(
      onTap: _toggle,
      child: Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(_controller),
          // نسمع حالة الفيديو: لما يوقف تظهر أيقونة التشغيل فوقه
          ValueListenableBuilder<VideoPlayerValue>(
            valueListenable: _controller,
            builder: (_, value, __) => AnimatedOpacity(
              opacity: value.isPlaying ? 0 : 1,
              duration: const Duration(milliseconds: 200),
              child: Container(
                color: Colors.black26,
                child: const Center(
                  child: Icon(
                    Icons.play_circle_fill,
                    size: 72,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// مكان الفيديو أثناء التحميل أو لو فشل.
class _Placeholder extends StatelessWidget {
  final IconData? icon;
  final String? text;
  final bool loading;

  const _Placeholder({this.icon, this.text, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.mintSoft,
      child: Center(
        child: loading
            ? const CircularProgressIndicator(color: AppColors.teal)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 40, color: AppColors.tealMuted),
                  const SizedBox(height: 8),
                  Text(
                    text ?? '',
                    style: const TextStyle(color: AppColors.tealMuted),
                  ),
                ],
              ),
      ),
    );
  }
}
