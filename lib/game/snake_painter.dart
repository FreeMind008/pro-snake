import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../config/brand.dart';
import '../models/game_models.dart';
import 'snake_engine.dart';

class SnakeBoardPainter extends CustomPainter {
  SnakeBoardPainter({
    required this.engine,
    required this.skin,
    required this.theme,
  });

  final SnakeEngine engine;
  final SnakeSkin skin;
  final ArenaTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final cellW = size.width / engine.cols;
    final cellH = size.height / engine.rows;
    final cell = min(cellW, cellH);

    final boardW = cell * engine.cols;
    final boardH = cell * engine.rows;
    final offsetX = (size.width - boardW) / 2;
    final offsetY = (size.height - boardH) / 2;

    canvas.save();
    canvas.translate(offsetX, offsetY);

    // Subtle screen shake
    if (engine.shakeTimer > 0) {
      final t = engine.shakeTimer * 40;
      canvas.translate(
        sin(t) * engine.shakeIntensity,
        cos(t * 1.3) * engine.shakeIntensity * 0.7,
      );
    }

    final boardRect = Rect.fromLTWH(0, 0, boardW, boardH);
    final boardRRect = RRect.fromRectAndRadius(boardRect, Radius.circular(cell * 0.55));

    // Outer ambient glow
    final glowPaint = Paint()
      ..color = (engine.shieldFlashTimer > 0 ? BrandConfig.cyan : theme.outerGlow)
          .withValues(alpha: engine.shieldFlashTimer > 0 ? 0.55 : 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 14);
    canvas.drawRRect(boardRRect, glowPaint);

    // Clip inside board
    canvas.save();
    canvas.clipRRect(boardRRect);

    // Checkerboard background
    final pDark = Paint()..color = theme.boardDark;
    final pLight = Paint()..color = theme.boardLight;
    canvas.drawRect(boardRect, pDark);
    for (int y = 0; y < engine.rows; y++) {
      for (int x = 0; x < engine.cols; x++) {
        if ((x + y).isEven) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), pLight);
        }
      }
    }

    // Subtle ProDreems watermark emblem centered on the arena floor
    _drawWatermark(canvas, boardW, boardH, cell);

    // Subtle grid lines
    final gridPaint = Paint()
      ..color = theme.gridLine.withValues(alpha: 0.35)
      ..strokeWidth = 0.6;
    for (int x = 1; x < engine.cols; x++) {
      canvas.drawLine(Offset(x * cell, 0), Offset(x * cell, boardH), gridPaint);
    }
    for (int y = 1; y < engine.rows; y++) {
      canvas.drawLine(Offset(0, y * cell), Offset(boardW, y * cell), gridPaint);
    }

    // Obstacle walls with metallic bevel
    _drawWalls(canvas, cell);

    // Food items
    if (engine.mainFood != null) {
      _drawFood(canvas, engine.mainFood!, cell);
    }
    if (engine.bonusFood != null) {
      _drawFood(canvas, engine.bonusFood!, cell);
    }

    // Snake body + head
    _drawSnake(canvas, cell);

    // Particles
    for (final p in engine.particles) {
      final paint = Paint()
        ..color = p.color.withValues(alpha: p.alpha)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(p.x * cell, p.y * cell), p.radius * cell, paint);
    }

    // Floating score / status text
    for (final ft in engine.floatingTexts) {
      final tp = TextPainter(
        text: TextSpan(
          text: ft.text,
          style: TextStyle(
            color: ft.color.withValues(alpha: ft.alpha),
            fontSize: (cell * 0.66).clamp(11.0, 20.0),
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: ft.alpha * 0.9),
                blurRadius: 6,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(ft.x * cell - tp.width / 2, ft.y * cell - tp.height / 2));
    }

    canvas.restore(); // end clip

    // Crisp outer border (dashed/glowing look when wrap walls is active)
    final borderPaint = Paint()
      ..color = engine.wrapWalls
          ? BrandConfig.cyan.withValues(alpha: 0.72)
          : theme.outerGlow.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = engine.wrapWalls ? 2.4 : 1.8;
    canvas.drawRRect(boardRRect, borderPaint);

    canvas.restore();
  }

  void _drawWatermark(Canvas canvas, double boardW, double boardH, double cell) {
    final tp = TextPainter(
      text: TextSpan(
        text: BrandConfig.brandBadge,
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.045),
          fontSize: cell * 1.45,
          fontWeight: FontWeight.w900,
          letterSpacing: cell * 0.25,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset((boardW - tp.width) / 2, (boardH - tp.height) / 2),
    );
  }

  void _drawWalls(Canvas canvas, double cell) {
    final fill = Paint()..color = theme.wallFill;
    final edge = Paint()
      ..color = theme.wallBorder.withValues(alpha: 0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final shine = Paint()..color = Colors.white.withValues(alpha: 0.12);

    for (final w in engine.walls) {
      final pad = cell * 0.08;
      final rect = Rect.fromLTWH(w.x * cell + pad, w.y * cell + pad, cell - pad * 2, cell - pad * 2);
      final rr = RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.22));
      canvas.drawRRect(rr, fill);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rect.left + 2, rect.top + 2, rect.width - 4, rect.height * 0.32),
          Radius.circular(cell * 0.12),
        ),
        shine,
      );
      canvas.drawRRect(rr, edge);
    }
  }

  void _drawFood(Canvas canvas, FoodItem item, double cell) {
    final cx = (item.pos.x + 0.5) * cell;
    final cy = (item.pos.y + 0.5) * cell;
    final pulse = 1.0 + 0.10 * sin(engine.animTime * 6.5);
    final r = cell * 0.37 * pulse;

    Color primary;
    Color glow;
    IconData? glyph;

    switch (item.kind) {
      case FoodKind.apple:
        primary = const Color(0xFFFB7185);
        glow = const Color(0xFFF43F5E);
      case FoodKind.golden:
        primary = const Color(0xFFFACC15);
        glow = const Color(0xFFEAB308);
      case FoodKind.timeOrb:
        primary = const Color(0xFF22D3EE);
        glow = const Color(0xFF06B6D4);
        glyph = Icons.add_alarm_rounded;
      case FoodKind.shield:
        primary = const Color(0xFF38BDF8);
        glow = const Color(0xFF0284C7);
        glyph = Icons.shield_rounded;
      case FoodKind.slowMo:
        primary = const Color(0xFFA78BFA);
        glow = const Color(0xFF7C3AED);
        glyph = Icons.hourglass_bottom_rounded;
      case FoodKind.shrink:
        primary = const Color(0xFF34D399);
        glow = const Color(0xFF059669);
        glyph = Icons.compress_rounded;
      case FoodKind.magnet:
        primary = const Color(0xFFF472B6);
        glow = const Color(0xFFDB2777);
        glyph = Icons.bolt_rounded;
    }

    // Soft halo
    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.45,
      Paint()
        ..color = glow.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // Remaining countdown ring for bonus food
    if (item.remainingSeconds != null) {
      final frac = (item.remainingSeconds! / 9.0).clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: cell * 0.47),
        -pi / 2,
        pi * 2 * frac,
        false,
        Paint()
          ..color = primary.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    if (item.kind == FoodKind.apple || item.kind == FoodKind.golden) {
      final grad = RadialGradient(
        center: const Alignment(-0.35, -0.35),
        radius: 0.9,
        colors: [
          Color.lerp(primary, Colors.white, 0.55)!,
          primary,
          glow,
        ],
      );
      canvas.drawCircle(
        Offset(cx, cy + cell * 0.03),
        r,
        Paint()..shader = grad.createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
      );
      // Leaf
      final leafPath = Path()
        ..moveTo(cx, cy - r * 0.72)
        ..quadraticBezierTo(cx + r * 0.55, cy - r * 1.35, cx + r * 0.72, cy - r * 0.65)
        ..quadraticBezierTo(cx + r * 0.25, cy - r * 0.45, cx, cy - r * 0.72);
      canvas.drawPath(leafPath, Paint()..color = const Color(0xFF4ADE80));
      // Stem
      canvas.drawLine(
        Offset(cx, cy - r * 0.65),
        Offset(cx - r * 0.1, cy - r * 1.08),
        Paint()
          ..color = const Color(0xFF92400E)
          ..strokeWidth = cell * 0.09
          ..strokeCap = StrokeCap.round,
      );
      // Gloss highlight
      canvas.drawCircle(
        Offset(cx - r * 0.32, cy - r * 0.22),
        r * 0.2,
        Paint()..color = Colors.white.withValues(alpha: 0.65),
      );
    } else {
      // Power-up orb badge
      canvas.drawCircle(Offset(cx, cy), r * 1.02, Paint()..color = primary.withValues(alpha: 0.92));
      canvas.drawCircle(
        Offset(cx, cy),
        r * 1.02,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      if (glyph != null) {
        final tp = TextPainter(
          text: TextSpan(
            text: String.fromCharCode(glyph.codePoint),
            style: TextStyle(
              fontFamily: glyph.fontFamily,
              package: glyph.fontPackage,
              color: const Color(0xFF06101B),
              fontSize: r * 1.28,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
      }
    }
  }

  Offset _lerpPos(GridPos prev, GridPos curr, double t, double cell) {
    // Avoid interpolating across the entire board when wrapping through a portal edge.
    if ((curr.x - prev.x).abs() > 1 || (curr.y - prev.y).abs() > 1) {
      return Offset((curr.x + 0.5) * cell, (curr.y + 0.5) * cell);
    }
    return Offset(
      (prev.x + (curr.x - prev.x) * t + 0.5) * cell,
      (prev.y + (curr.y - prev.y) * t + 0.5) * cell,
    );
  }

  void _drawSnake(Canvas canvas, double cell) {
    if (engine.snake.isEmpty) return;
    final t = engine.status == GameStatus.playing ? engine.moveProgress : 1.0;

    final centers = <Offset>[];
    for (int i = 0; i < engine.snake.length; i++) {
      final curr = engine.snake[i];
      final prev = i < engine.prevSnake.length ? engine.prevSnake[i] : curr;
      centers.add(_lerpPos(prev, curr, t, cell));
    }

    // Active shield aura around head
    if (engine.hasShield) {
      final pulse = 1.0 + 0.14 * sin(engine.animTime * 8);
      canvas.drawCircle(
        centers.first,
        cell * 0.78 * pulse,
        Paint()
          ..color = BrandConfig.cyan.withValues(alpha: 0.25)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        centers.first,
        cell * 0.78 * pulse,
        Paint()
          ..color = BrandConfig.cyan.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Draw connecting capsule segments back-to-front so head renders cleanly on top
    final len = centers.length;
    for (int i = len - 1; i >= 1; i--) {
      final frac = i / max(1, len - 1);
      final color = Color.lerp(skin.bodyStart, skin.bodyEnd, frac)!;
      final segRadius = cell * (0.43 - frac * 0.16);
      final a = centers[i];
      final b = centers[i - 1];

      // Skip long wrap-around line
      if ((a - b).distance < cell * 1.8) {
        canvas.drawLine(
          a,
          b,
          Paint()
            ..color = color
            ..strokeWidth = segRadius * 2
            ..strokeCap = StrokeCap.round,
        );
      } else {
        canvas.drawCircle(a, segRadius, Paint()..color = color);
      }

      // Dorsal diamond scale accent on alternating segments
      if (i.isOdd && i < len - 1) {
        canvas.drawCircle(
          a,
          segRadius * 0.34,
          Paint()..color = skin.accentColor.withValues(alpha: 0.55),
        );
      }
    }

    // Head
    final head = centers.first;
    final dir = engine.direction;
    final headR = cell * 0.48;

    // Head glow
    canvas.drawCircle(
      head,
      headR * 1.25,
      Paint()
        ..color = skin.headColor.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // Flicking forked tongue
    if (engine.status == GameStatus.playing && sin(engine.animTime * 9.0) > 0.55) {
      final tongueBase = head + Offset(dir.dx * headR * 0.85, dir.dy * headR * 0.85);
      final tip = tongueBase + Offset(dir.dx * cell * 0.34, dir.dy * cell * 0.34);
      final perp = Offset(-dir.dy.toDouble(), dir.dx.toDouble());
      final tp = Paint()
        ..color = const Color(0xFFFB7185)
        ..strokeWidth = max(1.4, cell * 0.08)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(tongueBase, tip, tp);
      canvas.drawLine(tip, tip + Offset(dir.dx * cell * 0.14, dir.dy * cell * 0.14) + perp * (cell * 0.11), tp);
      canvas.drawLine(tip, tip + Offset(dir.dx * cell * 0.14, dir.dy * cell * 0.14) - perp * (cell * 0.11), tp);
    }

    // Head circle
    canvas.drawCircle(head, headR, Paint()..color = skin.headColor);
    // Top crown highlight
    canvas.drawCircle(
      head - Offset(dir.dx * headR * 0.12, dir.dy * headR * 0.12),
      headR * 0.36,
      Paint()..color = skin.accentColor.withValues(alpha: 0.65),
    );

    // Eyes positioned perpendicular to movement direction
    final forward = Offset(dir.dx.toDouble(), dir.dy.toDouble());
    final side = Offset(-dir.dy.toDouble(), dir.dx.toDouble());
    final eyeL = head + forward * (headR * 0.28) + side * (headR * 0.44);
    final eyeR = head + forward * (headR * 0.28) - side * (headR * 0.44);

    final whitePaint = Paint()..color = Colors.white;
    final pupilPaint = Paint()..color = skin.eyeColor;
    canvas.drawCircle(eyeL, headR * 0.26, whitePaint);
    canvas.drawCircle(eyeR, headR * 0.26, whitePaint);
    canvas.drawCircle(eyeL + forward * (headR * 0.08), headR * 0.14, pupilPaint);
    canvas.drawCircle(eyeR + forward * (headR * 0.08), headR * 0.14, pupilPaint);
  }

  @override
  bool shouldRepaint(covariant SnakeBoardPainter oldDelegate) => true;
}

/// Small static preview painter used in the Garage skin & theme cards.
class SkinPreviewPainter extends CustomPainter {
  SkinPreviewPainter({required this.skin, required this.theme});

  final SnakeSkin skin;
  final ArenaTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12));
    canvas.drawRRect(bg, Paint()..color = theme.boardDark);
    canvas.drawRRect(
      bg,
      Paint()
        ..color = theme.outerGlow.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final y = size.height * 0.5;
    final pts = [
      Offset(size.width * 0.20, y + 6),
      Offset(size.width * 0.34, y - 5),
      Offset(size.width * 0.48, y + 5),
      Offset(size.width * 0.62, y - 4),
      Offset(size.width * 0.77, y),
    ];

    for (int i = 0; i < pts.length - 1; i++) {
      final frac = 1.0 - (i / (pts.length - 1));
      final color = Color.lerp(skin.bodyStart, skin.bodyEnd, frac)!;
      final stroke = 9.0 + (i * 1.8);
      canvas.drawLine(
        pts[i],
        pts[i + 1],
        Paint()
          ..color = color
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(pts[i + 1], stroke * 0.16, Paint()..color = skin.accentColor.withValues(alpha: 0.7));
    }

    final head = pts.last;
    canvas.drawCircle(head, 9.5, Paint()..color = skin.headColor);
    canvas.drawCircle(head + const Offset(2.5, -3.5), 2.4, Paint()..color = Colors.white);
    canvas.drawCircle(head + const Offset(2.5, 3.5), 2.4, Paint()..color = Colors.white);
    canvas.drawCircle(head + const Offset(3.3, -3.5), 1.3, Paint()..color = skin.eyeColor);
    canvas.drawCircle(head + const Offset(3.3, 3.5), 1.3, Paint()..color = skin.eyeColor);
  }

  @override
  bool shouldRepaint(covariant SkinPreviewPainter oldDelegate) =>
      oldDelegate.skin.id != skin.id || oldDelegate.theme.id != theme.id;
}
