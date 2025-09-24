import 'package:flutter/material.dart';

class DragColoredBallsScreen extends StatefulWidget {
  const DragColoredBallsScreen({super.key});

  @override
  State<DragColoredBallsScreen> createState() => _DragColoredBallsScreenState();
}

class _DragColoredBallsScreenState extends State<DragColoredBallsScreen>
    with TickerProviderStateMixin {
  final Map<Color, bool> _matchedBalls = {
    Colors.brown: false,
    Colors.pink: false,
    Colors.teal: false,
  };

  final Map<Color, bool> _isDraggedOver = {
    Colors.brown: false,
    Colors.pink: false,
    Colors.teal: false,
  };

  late Map<Color, AnimationController> _successAnimations;
  late Map<Color, Animation<double>> _scaleAnimations;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _successAnimations = {
      Colors.brown: AnimationController(
        duration: const Duration(milliseconds: 500),
        vsync: this,
      ),
      Colors.pink: AnimationController(
        duration: const Duration(milliseconds: 500),
        vsync: this,
      ),
      Colors.teal: AnimationController(
        duration: const Duration(milliseconds: 500),
        vsync: this,
      ),
    };

    _scaleAnimations = {
      Colors.brown: Tween<double>(begin: 1.0, end: 1.2).animate(
        CurvedAnimation(
          parent: _successAnimations[Colors.brown]!,
          curve: Curves.elasticOut,
        ),
      ),
      Colors.pink: Tween<double>(begin: 1.0, end: 1.2).animate(
        CurvedAnimation(
          parent: _successAnimations[Colors.pink]!,
          curve: Curves.elasticOut,
        ),
      ),
      Colors.teal: Tween<double>(begin: 1.0, end: 1.2).animate(
        CurvedAnimation(
          parent: _successAnimations[Colors.teal]!,
          curve: Curves.elasticOut,
        ),
      ),
    };
  }

  @override
  void dispose() {
    for (var controller in _successAnimations.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _onBallMatched(Color color) {
    setState(() {
      _matchedBalls[color] = true;
    });
    _successAnimations[color]!.forward().then((_) {
      _successAnimations[color]!.reverse();
    });
  }

  void _resetGame() {
    setState(() {
      _matchedBalls.updateAll((key, value) => false);
      _isDraggedOver.updateAll((key, value) => false);
    });
    for (var controller in _successAnimations.values) {
      controller.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Drag Colored Balls'),
        backgroundColor: Colors.brown.shade100,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _resetGame),
        ],
        foregroundColor: Colors.brown,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.brown.shade50, Colors.pink.shade50],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildDraggableBall(Colors.brown),
                      _buildDraggableBall(Colors.pink),
                      _buildDraggableBall(Colors.teal),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildDropTarget(Colors.brown),
                      _buildDropTarget(Colors.pink),
                      _buildDropTarget(Colors.teal),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(32),
                child: _buildProgressIndicator(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDraggableBall(Color color) {
    final isMatched = _matchedBalls[color] ?? false;

    if (isMatched) {
      return Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color.withValues(alpha: 0.3), width: 2),
          color: Colors.white,
        ),
        child: Icon(Icons.check, color: color, size: 40),
      );
    }

    return Draggable<Color>(
      data: color,
      feedback: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
      childWhenDragging: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.3),
          border: Border.all(color: color, width: 2, style: BorderStyle.solid),
        ),
      ),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropTarget(Color color) {
    final isMatched = _matchedBalls[color] ?? false;
    final isDraggedOver = _isDraggedOver[color] ?? false;

    return AnimatedBuilder(
      animation: _scaleAnimations[color]!,
      builder: (context, child) {
        return Transform.scale(
          scale: isMatched ? _scaleAnimations[color]!.value : 1.0,
          child: DragTarget<Color>(
            onWillAcceptWithDetails: (details) {
              setState(() {
                _isDraggedOver[color] = details.data == color;
              });
              return details.data == color;
            },
            onLeave: (data) {
              setState(() {
                _isDraggedOver[color] = false;
              });
            },
            onAcceptWithDetails: (details) {
              setState(() {
                _isDraggedOver[color] = false;
              });
              if (details.data == color) {
                _onBallMatched(color);
              }
            },
            builder: (context, candidateData, rejectedData) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: isMatched
                      ? color
                      : (isDraggedOver
                            ? color.withValues(alpha: 0.3)
                            : Colors.white),
                  border: Border.all(
                    color: color,
                    width: isDraggedOver ? 4 : 2,
                  ),
                  boxShadow: [
                    if (isDraggedOver || isMatched)
                      BoxShadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: isMatched
                    ? Icon(Icons.check_circle, color: Colors.white, size: 50)
                    : (isDraggedOver
                          ? Icon(
                              Icons.add_circle_outline,
                              color: color,
                              size: 40,
                            )
                          : Container()),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildProgressIndicator() {
    final completedCount = _matchedBalls.values
        .where((matched) => matched)
        .length;
    final totalCount = _matchedBalls.length;

    if (completedCount == totalCount) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.teal.shade100,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.teal, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.celebration, color: Colors.teal.shade700, size: 30),
            const SizedBox(width: 8),
            Text(
              'Congratulations! All balls matched!',
              style: TextStyle(
                color: Colors.teal.shade700,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Progress: $completedCount/$totalCount',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.brown.shade700,
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 100,
          child: LinearProgressIndicator(
            value: completedCount / totalCount,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.brown.shade400),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }
}
