/// Flame game overlay for the TechFit workout screen.
///
/// Renders a transparent overlay on top of the camera preview with:
/// - Detection status indicator (green/red dot)
/// - Skeleton with thick limb lines + labelled joint dots
/// - Rep counter ring
/// - XP progress bar
/// - Floating "Perfect!" / "Good!" text pop-ups
/// - Debug angle readout (when debug mode is on)
library;

import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/material.dart' show Colors;

import '../Models/workout_session.dart';
import '../engine/pose_comparison_engine.dart';

// ---------------------------------------------------------------------------
// Main Flame Game
// ---------------------------------------------------------------------------

class WorkoutOverlayGame extends FlameGame {
  WorkoutOverlayGame();

  WorkoutSession? _session;
  Map<int, Landmark> _landmarks = {};
  bool _isBodyDetected = false;
  bool showDebugInfo = true; // toggle from workout screen
  String _debugAngleText = '';
  String _debugPhaseText = '';

  late final RepCounterComponent _repCounter;
  late final XpBarComponent _xpBar;

  @override
  Color backgroundColor() => const Color(0x00000000);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _repCounter = RepCounterComponent();
    _xpBar = XpBarComponent();
    add(_repCounter);
    add(_xpBar);
  }

  void updateSession(WorkoutSession? session) {
    _session = session;
    if (session != null) {
      _debugPhaseText = session.currentPhase == RepPhase.extended
          ? 'EXTENDED'
          : 'CONTRACTED';
    }
  }

  void updateLandmarks(Map<int, Landmark> landmarks) {
    _landmarks = landmarks;
    _isBodyDetected = landmarks.isNotEmpty;
  }

  void setDetected(bool detected) {
    _isBodyDetected = detected;
    if (!detected) _landmarks = {};
  }

  void setDebugAngleText(String text) {
    _debugAngleText = text;
  }

  void pushXpEvent(XpEvent event) {
    add(XpPopUpComponent(event: event, gameSize: size));
  }

  // ---- Render Loop ---------------------------------------------------------

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    _renderDetectionIndicator(canvas);
    _renderSkeleton(canvas);
    if (showDebugInfo) {
      _renderDebugPanel(canvas);
    }
  }

  // ---- Detection Indicator (top-right) -------------------------------------

  void _renderDetectionIndicator(Canvas canvas) {
    final x = size.x - 48;
    const y = 80.0;

    // Pulsing green dot when detected, static red when not.
    final color = _isBodyDetected
        ? const Color(0xFF00FF88)
        : const Color(0xFFFF4444);

    // Outer glow
    canvas.drawCircle(
      Offset(x, y),
      14,
      Paint()
        ..color = color.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Solid dot
    canvas.drawCircle(Offset(x, y), 8, Paint()..color = color);

    // Label
    final label = _isBodyDetected ? 'TRACKING' : 'NO BODY';
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(x - tp.width / 2, y + 16));
  }

  // ---- Skeleton Drawing ----------------------------------------------------

  void _renderSkeleton(Canvas canvas) {
    if (_landmarks.isEmpty) return;

    // Joint dots – larger and colour-coded by confidence
    for (final entry in _landmarks.entries) {
      final lm = entry.value.toCanvas(size.x, size.y);
      final conf = entry.value.confidence;

      // Green = high confidence, Yellow = medium, Red = low
      Color dotColor;
      if (conf >= 0.7) {
        dotColor = const Color(0xFF00FF88);
      } else if (conf >= 0.4) {
        dotColor = const Color(0xFFFFDD00);
      } else {
        dotColor = const Color(0xFFFF4444);
      }

      // Outer glow
      canvas.drawCircle(
        Offset(lm.x, lm.y),
        10,
        Paint()
          ..color = dotColor.withValues(alpha: 0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );

      // Solid dot
      canvas.drawCircle(Offset(lm.x, lm.y), 6, Paint()..color = dotColor);
    }

    // Limb connections – thicker neon lines
    const connections = [
      [11, 13], [13, 15], // left arm
      [12, 14], [14, 16], // right arm
      [11, 12],           // shoulders
      [11, 23], [12, 24], // torso
      [23, 24],           // hips
      [23, 25], [25, 27], // left leg
      [24, 26], [26, 28], // right leg
    ];

    final linePaint = Paint()
      ..color = const Color(0xFF00D9FF)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = const Color(0xFF00D9FF).withValues(alpha: 0.3)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    for (final pair in connections) {
      final a = _landmarks[pair[0]];
      final b = _landmarks[pair[1]];
      if (a != null && b != null) {
        final pa = a.toCanvas(size.x, size.y);
        final pb = b.toCanvas(size.x, size.y);
        final from = Offset(pa.x, pa.y);
        final to = Offset(pb.x, pb.y);
        canvas.drawLine(from, to, glowPaint); // glow
        canvas.drawLine(from, to, linePaint); // crisp line
      }
    }
  }

  // ---- Debug Panel (bottom-left) -------------------------------------------

  void _renderDebugPanel(Canvas canvas) {
    final panelX = 12.0;
    final panelY = size.y - 200.0;
    const lineHeight = 16.0;

    // Semi-transparent background
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(panelX, panelY, 200, 110),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xCC000000),
    );

    final lines = [
      'Landmarks: ${_landmarks.length}',
      'Phase: $_debugPhaseText',
      _debugAngleText.isNotEmpty ? 'Angle: $_debugAngleText' : 'Angle: --',
      'Detected: ${_isBodyDetected ? "YES ✅" : "NO ❌"}',
      'Reps: ${_session?.repCount ?? 0} / ${_session?.target ?? 0}',
    ];

    for (int i = 0; i < lines.length; i++) {
      final tp = TextPainter(
        text: TextSpan(
          text: lines[i],
          style: const TextStyle(
            color: Color(0xFFCCCCCC),
            fontSize: 12,
            fontFamily: 'monospace',
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(panelX + 8, panelY + 10 + i * lineHeight));
    }
  }

  WorkoutSession? get session => _session;
}

// ---------------------------------------------------------------------------
// Rep Counter – circular arc in the top-left corner
// ---------------------------------------------------------------------------

class RepCounterComponent extends PositionComponent
    with HasGameReference<WorkoutOverlayGame> {
  RepCounterComponent()
    : super(position: Vector2(24, 24), size: Vector2(100, 100));

  @override
  void render(Canvas canvas) {
    final session = game.session;
    if (session == null) return;

    final center = Offset(size.x / 2, size.y / 2);
    final radius = size.x / 2 - 6;

    // Background ring.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0x33FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6,
    );

    // Progress arc.
    final sweep = session.progress * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = const Color(0xFF00D9FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );

    // Rep number text.
    final tp = TextPainter(
      text: TextSpan(
        text: '${session.repCount}',
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 28,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );

    // "reps" label below number.
    final labelTp = TextPainter(
      text: const TextSpan(
        text: 'reps',
        style: TextStyle(color: Color(0xAAFFFFFF), fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    labelTp.paint(
      canvas,
      Offset(center.dx - labelTp.width / 2, center.dy + tp.height / 2 + 2),
    );
  }
}

// ---------------------------------------------------------------------------
// XP Bar – horizontal bar near the bottom
// ---------------------------------------------------------------------------

class XpBarComponent extends PositionComponent
    with HasGameReference<WorkoutOverlayGame> {
  XpBarComponent() : super(size: Vector2(1, 1));

  static const double _barHeight = 14;
  static const double _hPad = 24;
  static const double _bottomOffset = 80;

  @override
  void render(Canvas canvas) {
    final session = game.session;
    if (session == null) return;

    final barWidth = game.size.x - _hPad * 2;
    final barY = game.size.y - _bottomOffset;

    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(_hPad, barY, barWidth, _barHeight),
      const Radius.circular(7),
    );
    canvas.drawRRect(bgRect, Paint()..color = const Color(0x44FFFFFF));

    final fillWidth = barWidth * session.progress;
    if (fillWidth > 0) {
      final fillRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(_hPad, barY, fillWidth, _barHeight),
        const Radius.circular(7),
      );
      canvas.drawRRect(fillRect, Paint()..color = const Color(0xFF00D9FF));
    }

    final tp = TextPainter(
      text: TextSpan(
        text: '${session.totalXp} XP',
        style: const TextStyle(
          color: Color(0xFFFFFFFF),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(_hPad + barWidth / 2 - tp.width / 2, barY + _barHeight + 6),
    );
  }
}

// ---------------------------------------------------------------------------
// XP Pop-Up – animated floating text
// ---------------------------------------------------------------------------

class XpPopUpComponent extends PositionComponent {
  final XpEvent event;
  final Vector2 gameSize;
  double _elapsed = 0;

  static const double _duration = 1.5;

  XpPopUpComponent({required this.event, required this.gameSize})
    : super(position: Vector2(gameSize.x / 2, gameSize.y * 0.35));

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position.y -= 60 * dt;
    if (_elapsed >= _duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final opacity = (1.0 - (_elapsed / _duration)).clamp(0.0, 1.0);

    Color textColor;
    double fontSize;
    switch (event.quality) {
      case XpEventQuality.perfect:
        textColor = const Color(0xFF00D9FF);
        fontSize = 32;
      case XpEventQuality.good:
        textColor = Colors.greenAccent;
        fontSize = 26;
      case XpEventQuality.warning:
        textColor = Colors.orangeAccent;
        fontSize = 22;
    }

    final tp = TextPainter(
      text: TextSpan(
        text: event.label,
        style: TextStyle(
          color: textColor.withValues(alpha: opacity),
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              color: const Color(0x88000000).withValues(alpha: opacity * 0.5),
              blurRadius: 8,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(canvas, Offset(-tp.width / 2, 0));
  }
}
