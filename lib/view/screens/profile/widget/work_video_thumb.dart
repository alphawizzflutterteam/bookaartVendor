import 'dart:io';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Compact work-portfolio video preview with tap-to-play fullscreen.
class WorkVideoThumb extends StatefulWidget {
  final String? filePath;
  final String? networkUrl;
  final double width;
  final double height;

  const WorkVideoThumb({
    Key? key,
    this.filePath,
    this.networkUrl,
    this.width = 88,
    this.height = 88,
  }) : super(key: key);

  @override
  State<WorkVideoThumb> createState() => _WorkVideoThumbState();
}

class _WorkVideoThumbState extends State<WorkVideoThumb> {
  VideoPlayerController? _controller;
  bool _hasError = false;
  int _initToken = 0;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  @override
  void didUpdateWidget(covariant WorkVideoThumb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath ||
        oldWidget.networkUrl != widget.networkUrl) {
      _disposeController();
      _initController();
    }
  }

  Future<void> _initController() async {
    final token = ++_initToken;
    final filePath = widget.filePath?.trim() ?? '';
    final networkUrl = widget.networkUrl?.trim() ?? '';

    late final VideoPlayerController controller;
    if (filePath.isNotEmpty) {
      controller = VideoPlayerController.file(File(filePath));
    } else if (networkUrl.isNotEmpty) {
      controller = VideoPlayerController.networkUrl(Uri.parse(networkUrl));
    } else {
      if (mounted) setState(() => _hasError = true);
      return;
    }

    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted || token != _initToken) {
        await controller.dispose();
        return;
      }
      await controller.setVolume(0);
      await controller.pause();
      if (mounted && token == _initToken) setState(() {});
    } catch (_) {
      if (mounted && token == _initToken) {
        setState(() => _hasError = true);
      }
    }
  }

  void _disposeController() {
    _initToken++;
    final old = _controller;
    _controller = null;
    _hasError = false;
    old?.dispose();
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  void _openFullscreen() {
    final filePath = widget.filePath?.trim() ?? '';
    final networkUrl = widget.networkUrl?.trim() ?? '';
    if (filePath.isEmpty && networkUrl.isEmpty) return;

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => _WorkVideoFullscreenDialog(
        filePath: filePath.isEmpty ? null : filePath,
        networkUrl: networkUrl.isEmpty ? null : networkUrl,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    Widget preview;

    if (controller != null && controller.value.isInitialized) {
      final size = controller.value.size;
      final w = size.width <= 0 ? 16.0 : size.width;
      final h = size.height <= 0 ? 9.0 : size.height;
      preview = FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: w,
          height: h,
          child: VideoPlayer(controller),
        ),
      );
    } else if (_hasError) {
      preview = const Center(
        child: Icon(Icons.videocam_off, color: Colors.white54, size: 22),
      );
    } else {
      preview = const Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white70,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: _openFullscreen,
      child: Container(
        width: widget.width,
        height: widget.height,
        color: const Color(0xFF1A1A1A),
        child: Stack(
          fit: StackFit.expand,
          children: [
            preview,
            Container(color: Colors.black26),
            const Center(
              child: Icon(
                Icons.play_circle_fill,
                color: Colors.white,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkVideoFullscreenDialog extends StatefulWidget {
  final String? filePath;
  final String? networkUrl;

  const _WorkVideoFullscreenDialog({
    this.filePath,
    this.networkUrl,
  });

  @override
  State<_WorkVideoFullscreenDialog> createState() =>
      _WorkVideoFullscreenDialogState();
}

class _WorkVideoFullscreenDialogState extends State<_WorkVideoFullscreenDialog> {
  VideoPlayerController? _controller;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final filePath = widget.filePath?.trim() ?? '';
    final networkUrl = widget.networkUrl?.trim() ?? '';

    late final VideoPlayerController controller;
    if (filePath.isNotEmpty) {
      controller = VideoPlayerController.file(File(filePath));
    } else if (networkUrl.isNotEmpty) {
      controller = VideoPlayerController.networkUrl(Uri.parse(networkUrl));
    } else {
      if (mounted) setState(() => _hasError = true);
      return;
    }

    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted) return;
      await controller.setLooping(true);
      await controller.play();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _controller = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    Widget player;
    if (controller != null && controller.value.isInitialized) {
      final ratio =
          controller.value.aspectRatio > 0 ? controller.value.aspectRatio : 16 / 9;
      player = AspectRatio(
        aspectRatio: ratio,
        child: GestureDetector(
          onTap: () {
            if (controller.value.isPlaying) {
              controller.pause();
            } else {
              controller.play();
            }
            setState(() {});
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              VideoPlayer(controller),
              if (!controller.value.isPlaying)
                const Icon(
                  Icons.play_circle_fill,
                  color: Colors.white,
                  size: 56,
                ),
            ],
          ),
        ),
      );
    } else if (_hasError) {
      player = const SizedBox(
        height: 180,
        child: Icon(
          Icons.videocam_off,
          color: Colors.white70,
          size: 64,
        ),
      );
    } else {
      player = const SizedBox(
        height: 180,
        child: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          Center(child: player),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }
}
