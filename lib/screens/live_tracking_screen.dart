import 'dart:async';
import 'package:flutter/material.dart';
import '../core/constants.dart';

class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  double _providerX = 50.0;
  double _providerY = 300.0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startSimulation();
  }

  void _startSimulation() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _providerX += 20;
          _providerY -= 15;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Live Tracking')),
      body: Stack(
        children: [
          CustomPaint(
            painter: _MapGridPainter(),
            size: Size.infinite,
          ),
          CustomPaint(
            painter: _RoadPainter(),
            size: Size.infinite,
          ),
          _buildDestinationMarker(),
          _buildProviderMarker(),
          _buildStatusOverlay(),
        ],
      ),
    );
  }

  Widget _buildDestinationMarker() {
    return const Positioned(
      top: 100,
      right: 50,
      child: Column(
        children: [
          Icon(Icons.home, size: 40, color: FixifyTheme.primary),
          Text('Your Home', style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildProviderMarker() {
    return AnimatedPositioned(
      duration: const Duration(seconds: 3),
      left: _providerX,
      top: _providerY,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)],
            ),
            child: const Icon(Icons.directions_car, color: FixifyTheme.primary),
          ),
          const SizedBox(height: 4),
          const Text('Provider', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildStatusOverlay() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: FixifyTheme.primary,
                  child: Icon(Icons.engineering, color: Colors.white),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Arriving in 12 mins', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Rahul Sharma is on the way', style: TextStyle(color: FixifyTheme.textSecondary)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.call, color: FixifyTheme.success),
                ),
              ],
            ),
            const SizedBox(height: 24),
            LinearProgressIndicator(
              value: 0.6,
              backgroundColor: FixifyTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.green.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    final linePaint = Paint()
      ..color = Colors.black12
      ..strokeWidth = 1;

    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), linePaint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), linePaint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class _RoadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..strokeWidth = 20
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(50, 300);
    path.lineTo(200, 300);
    path.lineTo(200, 100);
    path.lineTo(size.width - 50, 100);

    canvas.drawPath(path, roadPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
