import 'package:flutter/material.dart';

class CircleLoadingAnimationScreen extends StatefulWidget {
  const CircleLoadingAnimationScreen({super.key});

  @override
  _CircleLoadingAnimationScreenState createState() =>
      _CircleLoadingAnimationScreenState();
}

class _CircleLoadingAnimationScreenState
    extends State<CircleLoadingAnimationScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _dot1Scale;
  late Animation<double> _dot1Opacity;
  late Animation<double> _dot2Scale;
  late Animation<double> _dot2Opacity;
  late Animation<double> _dot3Scale;
  late Animation<double> _dot3Opacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _dot1Scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.1,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.2,
          end: 0.3,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0.3), weight: 60),
    ]).animate(_controller);

    _dot1Opacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.1,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 15,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 0.4,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 25,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0.4), weight: 60),
    ]).animate(_controller);

    _dot2Scale = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(0.3), weight: 10),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.3,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.2,
          end: 0.3,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0.3), weight: 50),
    ]).animate(_controller);

    _dot2Opacity = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(0.4), weight: 10),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.4,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 15,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 0.4,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 25,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0.4), weight: 50),
    ]).animate(_controller);

    _dot3Scale = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(0.3), weight: 20),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.3,
          end: 1.2,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.2,
          end: 0.3,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 20,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0.3), weight: 40),
    ]).animate(_controller);

    _dot3Opacity = TweenSequence<double>([
      TweenSequenceItem(tween: ConstantTween<double>(0.4), weight: 20),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.4,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 15,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.0,
          end: 0.4,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 25,
      ),
      TweenSequenceItem(tween: ConstantTween<double>(0.4), weight: 40),
    ]).animate(_controller);

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildDot({
    required Animation<double> scaleAnimation,
    required Animation<double> opacityAnimation,
    required Color color,
  }) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: scaleAnimation.value,
          child: Opacity(
            opacity: opacityAnimation.value,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Circle Loading Animation'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple.withValues(alpha: 0.6),
        foregroundColor: Colors.deepPurple[900],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.withValues(alpha: 0.6),
              Colors.deepPurple.withValues(alpha: 0.3),
            ],
          ),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildDot(
                scaleAnimation: _dot1Scale,
                opacityAnimation: _dot1Opacity,
                color: Colors.deepPurple[900]!,
              ),
              const SizedBox(width: 16),
              _buildDot(
                scaleAnimation: _dot2Scale,
                opacityAnimation: _dot2Opacity,
                color: Colors.deepPurple[900]!,
              ),
              const SizedBox(width: 16),
              _buildDot(
                scaleAnimation: _dot3Scale,
                opacityAnimation: _dot3Opacity,
                color: Colors.deepPurple[900]!,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
