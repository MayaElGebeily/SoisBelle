import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:untitled/screens/signUp.dart';
import 'package:video_player/video_player.dart';
import 'package:untitled/screens/main_screen.dart';

import '../providers/sign_in_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();

    _controller = VideoPlayerController.asset('assets/icons/Glowelle.mp4')
      ..initialize().then((_) {
        setState(() {});
        _controller.play();

        // When video finishes, decide where to go
        _controller.addListener(() async {
          final isFinished = _controller.value.position >= _controller.value.duration;
          if (isFinished && mounted) {
            final provider = Provider.of<SignInProvider>(context, listen: false);
            final autoLogin = await provider.shouldAutoLogin();

            if (!mounted) return;

            if (autoLogin) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MainScreen()),
              );
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SignUpScreen()),
              );
            }
          }
        });
      });

    _controller.setLooping(false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: _controller.value.isInitialized
          ? Center(
        child: AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: VideoPlayer(_controller),
        ),
      )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
