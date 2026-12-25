import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';

class WaterSortGame extends FlameGame with TapCallbacks, ScaleCallbacks {
  WaterSortGame({
    required GameViewModelState initialState,
    required this.onTubeTap,
    required this.onPourComplete,
  }) : _state = initialState;

  GameViewModelState _state;
  final Function(int) onTubeTap;
  final VoidCallback onPourComplete;

  static final Path _unitStarPath = _buildUnitStarPath();
  static final Paint _ripplePaint = Paint()..style = PaintingStyle.stroke;
  static final Paint _rippleGlowPaint = Paint()..style = PaintingStyle.stroke;
  static final Paint _particlePaint = Paint()..style = PaintingStyle.fill;

  static Path _buildUnitStarPath() {
    final path = Path();
    const double rOuter = 1.0;
    const double rInner = 0.4;
    for (int step = 0; step < 5; step++) {
      final double outerAngle = -math.pi / 2 + step * (math.pi * 2 / 5);
      final double innerAngle = -math.pi / 2 + (step + 0.5) * (math.pi * 2 / 5);
      if (step == 0) {
        path.moveTo(math.cos(outerAngle) * rOuter, math.sin(outerAngle) * rOuter);
      } else {
        path.lineTo(math.cos(outerAngle) * rOuter, math.sin(outerAngle) * rOuter);
      }
      path.lineTo(math.cos(innerAngle) * rInner, math.sin(innerAngle) * rInner);
    }
    path.close();
    return path;
  }

  double _zoom = 1.0;
  final Vector2 _pan = Vector2.zero();
  double _startZoom = 1.0;

  double get zoom => _zoom;
  Vector2 get pan => _pan;

  final List<TubeComponent> _tubes = [];
  List<TubeComponent> get tubes => _tubes;
  ActivePourAnimation? _activePour;

  final List<GameParticle> _particles = [];
  final List<TapRipple> _ripples = [];
  AudioPool? _pourPool;
  AudioPool? _tubeCompletePool;

  void updateState(GameViewModelState newState) {
    final bool levelChanged = _state.level?.levelNumber != newState.level?.levelNumber ||
        _state.randomSeed != newState.randomSeed ||
        _tubes.length != (newState.level?.tubes.length ?? 0);
    final bool needRelayout = levelChanged || _state.tubeSize != newState.tubeSize;
    final bool isUndo = newState.moveHistory.length < _state.moveHistory.length;

    _state = newState;
    if (levelChanged || isUndo) {
      _activePour?.reset();
      _activePour = null;
    }
    if (needRelayout) {
      _layoutTubes();
    }
    _syncTubes(isUndo: isUndo, levelChanged: levelChanged);
    if (levelChanged) {
      _zoom = 1.0;
      _pan.setZero();
      for (final t in _tubes) {
        t.sloshDisplacement = 0.0;
        t.sloshVelocity = 0.0;
      }
    }

    if (!newState.isInstantPouringEnabled && newState.pouringFromIndex != null && newState.pouringToIndex != null && _activePour == null) {
      _startLevelAnimation(newState.pouringFromIndex!, newState.pouringToIndex!);
      if (_activePour == null) {
        onPourComplete();
      }
    }
  }

  void _syncTubes({bool isUndo = false, bool levelChanged = false}) {
    final level = _state.level;
    if (level == null) return;

    for (int i = 0; i < _tubes.length; i++) {
      if (i < level.tubes.length) {
        final newTube = level.tubes[i];
        final oldTube = _tubes[i].tube;

        if (!levelChanged && !isUndo && newTube.isSolved && !oldTube.isSolved && !newTube.isEmpty) {
          if (!_state.isInstantPouringEnabled) {
            _spawnVictoryBurst(_tubes[i], newTube.topColor ?? const Color(0xFF00FFCC));
          }
          if (!_state.isInstantPouringEnabled && _state.isSoundEffectsEnabled) {
            _tubeCompletePool?.start().then((_) {}, onError: (_) {});
          }
        }

        if (isUndo && newTube != oldTube && !_state.isInstantPouringEnabled) {
          _tubes[i].sloshVelocity += 14.0;
        }

        _tubes[i].tube = newTube;
        if (isUndo) {
          _tubes[i].isAnimatingSource = false;
          _tubes[i].isAnimatingTarget = false;
        }
        _tubes[i].isSelected = _state.selectedTubeIndex == i;
        _tubes[i].isSuperHardModeEnabled = _state.isSuperHardModeEnabled;
        _tubes[i].isBlurSolvedTubesEnabled = _state.isBlurSolvedTubesEnabled;
        _tubes[i].isColorblindModeEnabled = _state.isColorblindModeEnabled;
        _tubes[i].isInstantPouringEnabled = _state.isInstantPouringEnabled;
        _tubes[i].isHintSource = _state.hintFromIndex == i;
        _tubes[i].isHintTarget = _state.hintToIndex == i;
      }
    }
  }

  void _startLevelAnimation(int fromIndex, int toIndex) {
    if (fromIndex >= _tubes.length || toIndex >= _tubes.length) return;

    final fromComp = _tubes[fromIndex];
    final toComp = _tubes[toIndex];

    final fromTube = fromComp.tube;
    final toTube = toComp.tube;

    if (fromTube.isEmpty) return;
    final colorToMove = fromTube.topColor!;

    int countToMove = 0;
    for (int i = fromTube.colors.length - 1; i >= 0; i--) {
      if (fromTube.colors[i] == colorToMove) {
        countToMove++;
      } else {
        break;
      }
    }

    final availableSpace = toTube.capacity - toTube.colors.length;
    final pourCount = countToMove.clamp(0, availableSpace);

    if (pourCount > 0) {
      _activePour = ActivePourAnimation(
        fromComponent: fromComp,
        toComponent: toComp,
        color: colorToMove,
        pourCount: pourCount,
        duration: _state.isSoundEffectsEnabled ? 0.65 : 0.2,
      );
      if (!_state.isInstantPouringEnabled && _state.isSoundEffectsEnabled) {
        _pourPool?.start().then((_) {}, onError: (_) {});
      }
    }
  }

  static const List<Color> _holidayBurstColors = [
    Color(0xFFFFD166),
    Color(0xFFE53935),
    Color(0xFF43A047),
    Color(0xFFFFFFFF),
  ];

  void _spawnVictoryBurst(TubeComponent tubeComp, Color color) {
    final random = math.Random();
    final center = tubeComp.position + tubeComp.size / 2;

    for (int i = 0; i < 35; i++) {
      final double speed = 80.0 + random.nextDouble() * 220.0;
      final double angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 1.5;
      final double maxLife = 0.6 + random.nextDouble() * 0.6;
      final particleColor = _state.isHolidayModeEnabled && i.isEven
          ? _holidayBurstColors[i % _holidayBurstColors.length]
          : color;

      _particles.add(
        GameParticle(
          position: center.clone(),
          velocity: Vector2(math.cos(angle) * speed, math.sin(angle) * speed),
          color: particleColor,
          size: 4.0 + random.nextDouble() * 4.0,
          life: 0.0,
          maxLife: maxLife,
          angle: random.nextDouble() * math.pi * 2,
          spinSpeed: (random.nextDouble() - 0.5) * 8.0,
          isStar: random.nextBool(),
        ),
      );
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    try {
      _pourPool = await FlameAudio.createPool('pouring.mp3', maxPlayers: 2);
      _tubeCompletePool = await FlameAudio.createPool('tube_complete.mp3', maxPlayers: 2);
    } catch (_) {}
  }

  @override
  void onRemove() {
    _pourPool?.dispose();
    _tubeCompletePool?.dispose();
    super.onRemove();
  }

  @override
  Color backgroundColor() {
    if (_state.isHolidayModeEnabled ||
        resolveBackgroundImage(_state.customBackgroundImagePath) != null) {
      return Colors.transparent;
    }
    return AppColors.bg;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _layoutTubes();
  }

  void _layoutTubes() {
    final level = _state.level;
    if (level == null) return;

    final double containerWidth = size.x;
    final double containerHeight = size.y;
    if (containerWidth <= 0 || containerHeight <= 0) return;

    final int tubeCount = level.tubes.length;
    if (tubeCount == 0) return;

    const double minMarginX = 10.0;
    const double minMarginY = 16.0;

    final int capacity = level.tubes.isNotEmpty ? level.tubes.first.capacity : 4;
    final int colorCount = level.colorCount;
    final double targetAspectRatio;
    final double minAspectRatio;
    final double maxAllowedWidth;

    switch (_state.tubeSize) {
      case 'slim':
        targetAspectRatio = 4.4;
        minAspectRatio = 3.6;
        maxAllowedWidth = 44.0;
        break;
      case 'medium':
        targetAspectRatio = 3.4;
        minAspectRatio = 2.9;
        maxAllowedWidth = 54.0;
        break;
      case 'wide':
        targetAspectRatio = 2.6;
        minAspectRatio = 2.2;
        maxAllowedWidth = 68.0;
        break;
      case 'adaptive':
      default:
        if (capacity >= 6 || colorCount >= 10) {
          targetAspectRatio = 4.4;
          minAspectRatio = 3.6;
          maxAllowedWidth = 44.0;
        } else if (capacity == 5 || colorCount >= 6) {
          targetAspectRatio = 3.6;
          minAspectRatio = 3.0;
          maxAllowedWidth = 52.0;
        } else {
          targetAspectRatio = 2.8;
          minAspectRatio = 2.3;
          maxAllowedWidth = 64.0;
        }
        break;
    }

    final List<int> candidateRows = [];
    if (tubeCount <= 4) {
      candidateRows.add(1);
    } else if (tubeCount <= 8) {
      candidateRows.addAll([2, capacity >= 6 ? 3 : 2]);
    } else if (tubeCount <= 12) {
      candidateRows.addAll([2, 3]);
    } else if (tubeCount <= 16) {
      candidateRows.addAll([3, 4]);
    } else {
      candidateRows.addAll([4, 5]);
    }

    List<int> bestRowCounts = [tubeCount];
    double bestTubeWidth = 40.0;
    double bestTubeHeight = 120.0;
    double bestSpacingX = 8.0;
    double bestSpacingY = 12.0;
    double bestStartY = 0.0;
    double bestScore = -1.0;

    for (final r in candidateRows) {
      final base = tubeCount ~/ r;
      final rem = tubeCount % r;
      final rowCounts = List.generate(r, (i) => base + (i < rem ? 1 : 0));
      final maxCols = rowCounts.first;
      if (maxCols == 0) continue;

      final availW = containerWidth - (minMarginX * 2);
      final availH = containerHeight - (minMarginY * 2);

      final double minSpacingX = (maxCols >= 5 || containerWidth < 360) ? 6.0 : 8.0;
      final double maxSpacingX = maxCols <= 3 ? 24.0 : 18.0;
      final double spacingY = (r >= 4 || containerHeight < 600) ? 8.0 : 12.0;

      final maxWFromWidth = (availW - (maxCols - 1) * minSpacingX) / maxCols;
      final maxHFromHeight = (availH - (r - 1) * spacingY) / r;

      for (double ar = targetAspectRatio; ar >= minAspectRatio; ar -= 0.05) {
        double w = math.min(maxWFromWidth, maxHFromHeight / ar);
        w = w.clamp(18.0, maxAllowedWidth);
        double h = (w * ar).clamp(18.0 * ar, maxHFromHeight);
        w = h / ar;

        final totalGridW = maxCols * w + (maxCols - 1) * minSpacingX;
        final totalGridH = r * h + (r - 1) * spacingY;

        if (totalGridW > availW + 0.5 || totalGridH > availH + 0.5) continue;

        double actualSpacingX = minSpacingX;
        if (maxCols > 1) {
          final remainingWidth = availW - (maxCols * w);
          actualSpacingX = (remainingWidth / (maxCols - 1)).clamp(minSpacingX, maxSpacingX);
        }

        final widestRowW = maxCols * w + (maxCols - 1) * actualSpacingX;
        final totalH = r * h + (r - 1) * spacingY;
        final widthUtil = widestRowW / containerWidth;

        final arCloseness = 1.0 - ((targetAspectRatio - ar) / (targetAspectRatio - minAspectRatio + 0.001)) * 0.35;
        final double score = (w * h) * (0.3 + widthUtil * 0.7) * arCloseness;

        if (score > bestScore) {
          bestScore = score;
          bestRowCounts = rowCounts;
          bestTubeWidth = w;
          bestTubeHeight = h;
          bestSpacingX = actualSpacingX;
          bestSpacingY = spacingY;
          bestStartY = (containerHeight - totalH) / 2;
        }
      }
    }

    if (_tubes.length != tubeCount) {
      removeAll(_tubes);
      _tubes.clear();

      for (int i = 0; i < tubeCount; i++) {
        final comp = TubeComponent(
          index: i,
          tube: level.tubes[i],
          isSelected: _state.selectedTubeIndex == i,
        )
          ..isSuperHardModeEnabled = _state.isSuperHardModeEnabled
          ..isBlurSolvedTubesEnabled = _state.isBlurSolvedTubesEnabled
          ..isColorblindModeEnabled = _state.isColorblindModeEnabled
          ..isInstantPouringEnabled = _state.isInstantPouringEnabled
          ..isHintSource = _state.hintFromIndex == i
          ..isHintTarget = _state.hintToIndex == i;
        _tubes.add(comp);
        add(comp);
      }
    }

    int currentTube = 0;
    for (int r = 0; r < bestRowCounts.length; r++) {
      final countInRow = bestRowCounts[r];
      final double rowWidth = countInRow * bestTubeWidth + (countInRow - 1) * bestSpacingX;
      final double rowStartX = (containerWidth - rowWidth) / 2;
      final double py = bestStartY + r * (bestTubeHeight + bestSpacingY);

      for (int c = 0; c < countInRow; c++) {
        if (currentTube >= tubeCount) break;
        final double px = rowStartX + c * (bestTubeWidth + bestSpacingX);
        _tubes[currentTube].size = Vector2(bestTubeWidth, bestTubeHeight);
        _tubes[currentTube].originalPosition = Vector2(px, py);
        _tubes[currentTube].position = _tubes[currentTube].originalPosition;
        _tubes[currentTube].angle = 0;
        currentTube++;
      }
    }
  }

  @override
  void onScaleStart(ScaleStartEvent event) {
    super.onScaleStart(event);
    _startZoom = _zoom;
  }

  @override
  void onScaleUpdate(ScaleUpdateEvent event) {
    super.onScaleUpdate(event);
    if (event.pointerCount >= 2) {
      _zoom = (_startZoom * event.scale).clamp(1.0, 2.5);
      _pan.add(event.focalPointDelta);
      final maxPanX = (size.x * (_zoom - 1.0)) / 2;
      final maxPanY = (size.y * (_zoom - 1.0)) / 2;
      _pan.x = _pan.x.clamp(-maxPanX, maxPanX);
      _pan.y = _pan.y.clamp(-maxPanY, maxPanY);
    }
  }

  @override
  void onScaleEnd(ScaleEndEvent event) {
    super.onScaleEnd(event);
    if (_zoom <= 1.0) {
      _pan.setZero();
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_activePour != null) return;

    Vector2 tapPos = event.localPosition;
    if (_zoom != 1.0 || _pan.x != 0 || _pan.y != 0) {
      final center = size / 2;
      tapPos = (tapPos - center - _pan) / _zoom + center;
    }

    TubeComponent? tappedTube;

    for (final tube in _tubes) {
      if (tube.containsPoint(tapPos)) {
        tappedTube = tube;
        break;
      }
    }

    if (tappedTube == null) {
      double minDistance = double.infinity;
      const double maxTouchMargin = 24.0;

      for (final tube in _tubes) {
        final Rect expandedBounds = tube.toRect().inflate(maxTouchMargin);
        if (expandedBounds.contains(tapPos.toOffset())) {
          final Vector2 center = tube.position + tube.size / 2;
          final double dist = center.distanceTo(tapPos);
          if (dist < minDistance) {
            minDistance = dist;
            tappedTube = tube;
          }
        }
      }
    }

    if (tappedTube != null) {
      final center = tappedTube.position + tappedTube.size / 2;
      if (!_state.isInstantPouringEnabled) {
        _ripples.add(
          TapRipple(
            position: center,
            radius: 5.0,
            maxRadius: tappedTube.size.x * 1.3,
            life: 0.0,
            maxLife: 0.3,
            color: const Color(0xFF00FFCC),
          ),
        );
      }
      onTubeTap(tappedTube.index);
    }
  }

  @override
  void update(double dt) {
    final double safeDt = dt.clamp(0.0, 0.033);
    super.update(safeDt);

    if (_activePour != null) {
      final done = _activePour!.update(safeDt);
      if (done) {
        _activePour!.reset();
        _activePour = null;
        _syncTubes();
        onPourComplete();
      }
    }

    for (int i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.life += safeDt;
      if (p.life >= p.maxLife) {
        _particles.removeAt(i);
      } else {
        p.position += p.velocity * safeDt;
        p.velocity.y += 280.0 * safeDt;
        p.angle += p.spinSpeed * safeDt;
      }
    }

    for (int i = _ripples.length - 1; i >= 0; i--) {
      final r = _ripples[i];
      r.life += safeDt;
      if (r.life >= r.maxLife) {
        _ripples.removeAt(i);
      } else {
        r.radius = 5.0 + (r.maxRadius - 5.0) * (r.life / r.maxLife).clamp(0.0, 1.0);
      }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    if (_zoom != 1.0 || _pan.x != 0 || _pan.y != 0) {
      final center = size / 2;
      canvas.translate(center.x + _pan.x, center.y + _pan.y);
      canvas.scale(_zoom);
      canvas.translate(-center.x, -center.y);
    }
    super.render(canvas);

    for (final r in _ripples) {
      final double progress = (r.life / r.maxLife).clamp(0.0, 1.0);
      final double opacity = 1.0 - progress;

      _ripplePaint
        ..color = r.color.withValues(alpha: opacity * 0.4)
        ..strokeWidth = 2.4 - (1.2 * progress);
      canvas.drawCircle(Offset(r.position.x, r.position.y), r.radius, _ripplePaint);

      _rippleGlowPaint
        ..color = r.color.withValues(alpha: opacity * 0.2)
        ..strokeWidth = r.radius * 0.15;
      canvas.drawCircle(Offset(r.position.x, r.position.y), r.radius, _rippleGlowPaint);
    }

    for (final p in _particles) {
      final double progress = (p.life / p.maxLife).clamp(0.0, 1.0);
      final double opacity = 1.0 - progress;

      canvas.save();
      canvas.translate(p.position.x, p.position.y);
      canvas.rotate(p.angle);

      _particlePaint.color = p.color.withValues(alpha: opacity);

      if (p.isStar) {
        canvas.scale(p.size);
        canvas.drawPath(_unitStarPath, _particlePaint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: p.size * 1.5, height: p.size * 0.6),
          _particlePaint,
        );
      }

      canvas.restore();
    }
    canvas.restore();
  }
}

class TubeComponent extends PositionComponent {
  TubeComponent({
    required this.index,
    required this.tube,
    required this.isSelected,
  });

  final int index;
  Tube tube;
  bool isSelected;
  bool isSuperHardModeEnabled = false;
  bool isBlurSolvedTubesEnabled = false;
  bool isColorblindModeEnabled = true;
  bool isInstantPouringEnabled = false;
  bool isHintSource = false;
  bool isHintTarget = false;

  Vector2 originalPosition = Vector2.zero();
  double time = 0.0;
  final int bubbleSeed = math.Random().nextInt(1000000);

  bool isAnimatingSource = false;
  bool isAnimatingTarget = false;
  double animationProgress = 0.0;
  Color? animatingColor;
  int animatingPourCount = 0;

  bool _wasSelected = false;
  double sloshDisplacement = 0.0;
  double sloshVelocity = 0.0;
  ui.Picture? _frostPicture;
  double _frostW = 0.0;
  double _frostH = 0.0;
  ui.Picture? _highlightPicture;
  double _highlightW = 0.0;
  double _highlightH = 0.0;

  late final List<({double xRatio, double yRatio, double size, double speed})>
      _bubbles = _generateBubbles(bubbleSeed);

  static List<({double xRatio, double yRatio, double size, double speed})>
      _generateBubbles(int seed) {
    final random = math.Random(seed);
    return List.generate(7, (_) {
      return (
        xRatio: random.nextDouble(),
        yRatio: random.nextDouble(),
        size: random.nextDouble() * 2.2 + 1.2,
        speed: (random.nextInt(2) + 1).toDouble(),
      );
    });
  }

  static final Map<String, ui.Shader> _liquidShaderCache = {};
  static final Map<String, TextPainter> _iconPainterCache = {};
  static final Paint _liquidPaint = Paint();
  static final Path _liquidPath = Path();
  static final Paint _iconBgPaint = Paint()..style = PaintingStyle.fill;
  static final Paint _bubblePaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.35)
    ..style = PaintingStyle.fill;
  static final Paint _arrowPaint = Paint()..style = PaintingStyle.fill;
  static final Path _arrowPath = Path();

  static final Paint _tubeBgPaint = Paint()
    ..color = const Color(0xFF16161C).withValues(alpha: 0.85)
    ..style = PaintingStyle.fill;
  static final Paint _borderPaint = Paint()..style = PaintingStyle.stroke;
  static final Paint _glowPaint = Paint()..style = PaintingStyle.stroke;
  static final Paint _rimPaint = Paint()
    ..color = const Color(0xFF1F1F28)
    ..style = PaintingStyle.fill;
  static final Paint _rimBorderPaint = Paint()..style = PaintingStyle.stroke;

  @override
  void onRemove() {
    _frostPicture?.dispose();
    _frostPicture = null;
    _highlightPicture?.dispose();
    _highlightPicture = null;
    super.onRemove();
  }

  @override
  void update(double dt) {
    final double clampedDt = dt.clamp(0.0, 0.033);
    super.update(clampedDt);
    time += clampedDt;

    if (isInstantPouringEnabled) {
      sloshVelocity = 0.0;
      sloshDisplacement = 0.0;
      if (isSelected) {
        position.y = originalPosition.y - 18;
      } else {
        position.y = originalPosition.y;
      }
      return;
    }

    if (isSelected != _wasSelected) {
      _wasSelected = isSelected;
      sloshVelocity += isSelected ? 32.0 : -24.0;
    }

    final double springConstant = 120.0;
    final double damping = 4.5;
    final double acceleration = -springConstant * sloshDisplacement - damping * sloshVelocity;
    sloshVelocity += acceleration * clampedDt;
    sloshVelocity = sloshVelocity.clamp(-60.0, 60.0);
    sloshDisplacement += sloshVelocity * clampedDt;
    sloshDisplacement = sloshDisplacement.clamp(-15.0, 15.0);
    if (sloshDisplacement.abs() < 0.01 && sloshVelocity.abs() < 0.01) {
      sloshDisplacement = 0.0;
      sloshVelocity = 0.0;
    }

    if (isSelected) {
      position.y = originalPosition.y - 18 + 3.0 * math.sin(time * 6.0);
    } else if (isHintSource) {
      position.y = originalPosition.y - 14 + 2.5 * math.sin(time * 6.0);
    } else if (position.y != originalPosition.y) {
      position.y = originalPosition.y;
    }
  }

  IconData _getIconForColor(Color color) {
    return AppColors.getIconForColor(color);
  }

  @override
  void render(Canvas canvas) {
    final double bottomRadius = size.x / 2;
    const double topRadius = 6.0;
    const double borderWidth = 1.8;

    final RRect outerRRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, 0, size.x, size.y),
      bottomLeft: Radius.circular(bottomRadius),
      bottomRight: Radius.circular(bottomRadius),
      topLeft: const Radius.circular(topRadius),
      topRight: const Radius.circular(topRadius),
    );
    _tubeBgPaint.color = AppColors.isLight
        ? Colors.white.withValues(alpha: 0.65)
        : const Color(0xFF16161C).withValues(alpha: 0.85);
    canvas.drawRRect(outerRRect, _tubeBgPaint);

    canvas.save();
    canvas.clipRRect(RRect.fromRectAndCorners(
      Rect.fromLTWH(borderWidth, borderWidth, size.x - borderWidth * 2, size.y - borderWidth * 2),
      bottomLeft: Radius.circular(bottomRadius - borderWidth),
      bottomRight: Radius.circular(bottomRadius - borderWidth),
      topLeft: Radius.circular(topRadius - borderWidth),
      topRight: Radius.circular(topRadius - borderWidth),
    ));

    _renderLiquid(canvas);
    _renderIcons(canvas);
    _renderBubbles(canvas);
    _renderHighlights(canvas);

    if (isBlurSolvedTubesEnabled && tube.isSolved) {
      _renderIceFrostOverlay(canvas);
    }

    canvas.restore();

    final glowBorderWidth = isSelected || isHintSource || isHintTarget ? 2.8 : borderWidth;
    if (isSelected) {
      _borderPaint
        ..color = isInstantPouringEnabled
            ? const Color(0xFF00FFCC)
            : Color.fromARGB(
                255,
                (128 + 127 * math.sin(time * 5.0)).round(),
                255,
                (200 + 55 * math.sin(time * 5.0)).round(),
              )
        ..strokeWidth = glowBorderWidth;
    } else if (isHintSource) {
      _borderPaint
        ..color = const Color(0xFFFFB300)
        ..strokeWidth = glowBorderWidth;
    } else if (isHintTarget) {
      _borderPaint
        ..color = const Color(0xFF4CAF50)
        ..strokeWidth = glowBorderWidth;
    } else {
      _borderPaint
        ..color = AppColors.isLight
            ? const Color(0xFFB8C4D4)
            : const Color(0xFF2E2E38)
        ..strokeWidth = glowBorderWidth;
    }

    if (isSelected) {
      _glowPaint
        ..color = const Color(0xFF00FFCC).withValues(
            alpha: isInstantPouringEnabled
                ? 0.35
                : 0.35 + 0.15 * math.sin(time * 5.0))
        ..strokeWidth = glowBorderWidth + 4.0;
      canvas.drawRRect(outerRRect, _glowPaint);
    } else if (isHintSource || isHintTarget) {
      final hintColor = isHintSource ? const Color(0xFFFFB300) : const Color(0xFF4CAF50);
      _glowPaint
        ..color = hintColor.withValues(
            alpha: 0.35 + 0.15 * math.sin(time * 5.0))
        ..strokeWidth = glowBorderWidth + 4.0;
      canvas.drawRRect(outerRRect, _glowPaint);
    }

    canvas.drawRRect(outerRRect, _borderPaint);

    _rimPaint.color = AppColors.isLight
        ? const Color(0xFFDCE5F2)
        : const Color(0xFF1F1F28);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-2, -2.5, size.x + 2, 2.5),
        const Radius.circular(2.5),
      ),
      _rimPaint,
    );

    final rimBorderPaint = _rimBorderPaint
      ..color = isSelected
          ? const Color(0xFF00FFCC)
          : isHintSource
              ? const Color(0xFFFFB300)
              : isHintTarget
                  ? const Color(0xFF4CAF50)
                  : AppColors.isLight
                      ? const Color(0xFFB0BDD0)
                      : const Color(0xFF383845)
      ..strokeWidth = isSelected || isHintSource || isHintTarget ? 1.5 : 1.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-2, -2.5, size.x + 2, 2.5),
        const Radius.circular(2.5),
      ),
      rimBorderPaint,
    );

    if (isHintSource) {
      final pulse = math.sin(time * 6.0);
      _arrowPaint.color = const Color(0xFFFFB300);
      _arrowPath
        ..reset()
        ..moveTo(size.x / 2, -6.0 + pulse * 2.0)
        ..lineTo(size.x / 2 - 5.5, -14.0 + pulse * 2.0)
        ..lineTo(size.x / 2 + 5.5, -14.0 + pulse * 2.0)
        ..close();
      canvas.drawPath(_arrowPath, _arrowPaint);
    } else if (isHintTarget) {
      final pulse = math.sin(time * 6.0);
      _arrowPaint.color = const Color(0xFF4CAF50);
      _arrowPath
        ..reset()
        ..moveTo(size.x / 2, -6.0 - pulse * 2.0)
        ..lineTo(size.x / 2 - 5.5, -14.0 - pulse * 2.0)
        ..lineTo(size.x / 2 + 5.5, -14.0 - pulse * 2.0)
        ..close();
      canvas.drawPath(_arrowPath, _arrowPaint);
    }
  }

  void _renderLiquid(Canvas canvas) {
    final double segmentHeight = (size.y - 12) / tube.capacity;

    double liquidHeight = tube.colors.length.toDouble();
    if (isAnimatingSource) {
      liquidHeight = tube.colors.length - (animatingPourCount * animationProgress);
    } else if (isAnimatingTarget) {
      liquidHeight = tube.colors.length + (animatingPourCount * animationProgress);
    }

    if (liquidHeight <= 0.0) return;

    final int maxSegmentsToDraw = liquidHeight.ceil();

    final List<Color> visibleColors = [];
    for (int j = 0; j < maxSegmentsToDraw; j++) {
      if (j < tube.colors.length) {
        visibleColors.add(tube.colors[j]);
      } else {
        visibleColors.add(animatingColor ?? Colors.transparent);
      }
    }

    for (int i = 0; i < maxSegmentsToDraw; i++) {
      Color color = visibleColors[i];
      if (isBlurSolvedTubesEnabled && tube.isSolved) {
        // Subtle frosted icy tint keeping underlying liquid colors vibrant
        color = Color.alphaBlend(const Color(0x38E0F7FA), color);
      } else if (isSuperHardModeEnabled && visibleColors.isNotEmpty) {
        final Color topColor = visibleColors.last;
        int firstDifferentIndex = -1;
        for (int j = visibleColors.length - 1; j >= 0; j--) {
          if (visibleColors[j] != topColor) {
            firstDifferentIndex = j;
            break;
          }
        }
        if (i <= firstDifferentIndex) {
          color = const Color(0xFFFFFFFF);
        }
      }

      double heightFactor = 1.0;
      if (i >= liquidHeight - 1 && i < liquidHeight) {
        heightFactor = liquidHeight - i;
      }

      if (heightFactor <= 0.0) continue;

      double bottomY = size.y - (i * segmentHeight);
      double topY = bottomY - (segmentHeight * heightFactor);

      final double currentSlosh = (i == maxSegmentsToDraw - 1) ? sloshDisplacement.clamp(-15.0, 15.0) : 0.0;
      final double leftY = topY + currentSlosh;
      final double rightY = topY - currentSlosh;

      _liquidPath
        ..reset()
        ..moveTo(0, bottomY);

      if (i == 0) {
        _liquidPath.lineTo(size.x, bottomY);
      } else {
        _liquidPath.quadraticBezierTo(size.x / 2, bottomY + 3.5, size.x, bottomY);
      }

      _liquidPath.lineTo(size.x, rightY);

      if (i == maxSegmentsToDraw - 1) {
        if (isInstantPouringEnabled) {
          _liquidPath.lineTo(0, leftY);
        } else {
          final double amplitude = isSelected ? 3.5 : 2.0;
          for (double x = size.x; x > 0; x -= 4) {
            final double t = x / size.x;
            final double targetBaseY = leftY + (rightY - leftY) * t;
            final double waveY = targetBaseY +
                math.sin((x / size.x * 2.0 * math.pi) + (time * 5.0)) * amplitude +
                math.cos((x / size.x * 4.0 * math.pi) - (time * 2.5)) * (amplitude * 0.4);
            _liquidPath.lineTo(x, waveY);
          }
          final double leftWaveY = leftY +
              math.sin(time * 5.0) * amplitude +
              math.cos(-time * 2.5) * (amplitude * 0.4);
          _liquidPath.lineTo(0, leftWaveY);
        }
      } else {
        _liquidPath.quadraticBezierTo(size.x / 2, topY + 3.5, 0, topY);
      }

      _liquidPath.close();

      final shaderKey = '${color.toARGB32()}|${size.x.toStringAsFixed(1)}';
      final shader = _liquidShaderCache.putIfAbsent(shaderKey, () {
        if (_liquidShaderCache.length > 64) {
          _liquidShaderCache.clear();
        }
        final Color highlightColor = Color.alphaBlend(
          Colors.white.withValues(alpha: 0.22),
          color,
        );
        final Color shadowColor = Color.alphaBlend(
          Colors.black.withValues(alpha: 0.18),
          color,
        );
        return LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [shadowColor, highlightColor, color, shadowColor],
          stops: const [0.0, 0.22, 0.65, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, size.x, 1));
      });

      _liquidPaint.shader = shader;
      canvas.drawPath(_liquidPath, _liquidPaint);
    }
  }

  void _renderIcons(Canvas canvas) {
    if (!isColorblindModeEnabled) return;
    final double segmentHeight = (size.y - 12) / tube.capacity;

    int totalIcons = tube.colors.length;
    if (isAnimatingSource) {
      totalIcons = math.max(0, tube.colors.length - animatingPourCount);
    }

    final List<Color> visibleColors = [];
    for (int j = 0; j < totalIcons; j++) {
      visibleColors.add(tube.colors[j]);
    }

    for (int i = 0; i < totalIcons; i++) {
      if (isBlurSolvedTubesEnabled && tube.isSolved) continue;

      bool isWhite = false;
      if (isSuperHardModeEnabled && visibleColors.isNotEmpty) {
        final Color topColor = visibleColors.last;
        int firstDifferentIndex = -1;
        for (int j = visibleColors.length - 1; j >= 0; j--) {
          if (visibleColors[j] != topColor) {
            firstDifferentIndex = j;
            break;
          }
        }
        if (i <= firstDifferentIndex) {
          isWhite = true;
        }
      }

      if (isWhite) continue;

      final color = tube.colors[i];
      final double bottomY = size.y - (i * segmentHeight);
      final double centerY = bottomY - segmentHeight / 2;

      final icon = _getIconForColor(color);
      final codePoint = icon.codePoint;
      final fontFamily = icon.fontFamily ?? 'MaterialIcons';
      final iconColor = AppColors.getIconColorForColor(color);
      final isBlack = iconColor.computeLuminance() < 0.5;

      final maxDiameter = math.min(size.x * 0.85, segmentHeight * 0.85);
      _iconBgPaint.color =
          (isBlack ? Colors.black : Colors.white).withValues(alpha: 0.18);

      canvas.drawCircle(
        Offset(size.x / 2, centerY),
        maxDiameter / 2,
        _iconBgPaint,
      );

      final iconSize = maxDiameter * 0.8;
      final painterKey = '$codePoint|${iconSize.toStringAsFixed(1)}|$isBlack';
      final textPainter = _iconPainterCache.putIfAbsent(painterKey, () {
        if (_iconPainterCache.length > 64) {
          _iconPainterCache.clear();
        }
        return TextPainter(
          textDirection: TextDirection.ltr,
          text: TextSpan(
            text: String.fromCharCode(codePoint),
            style: TextStyle(
              fontSize: iconSize,
              fontFamily: fontFamily,
              color: (isBlack ? Colors.black87 : Colors.white)
                  .withValues(alpha: 0.85),
            ),
          ),
        )..layout();
      });
      textPainter.paint(
        canvas,
        Offset(
          (size.x - textPainter.width) / 2,
          centerY - textPainter.height / 2,
        ),
      );
    }
  }

  void _renderBubbles(Canvas canvas) {
    if (tube.colors.isEmpty || isInstantPouringEnabled) return;

    final double speedMultiplier = isSelected ? 1.8 : 1.0;

    double totalLiquidHeight = (tube.colors.length / tube.capacity) * (size.y - 12);
    if (isAnimatingSource) {
      totalLiquidHeight -= (animatingPourCount * animationProgress / tube.capacity) * (size.y - 12);
    } else if (isAnimatingTarget) {
      totalLiquidHeight += (animatingPourCount * animationProgress / tube.capacity) * (size.y - 12);
    }

    if (totalLiquidHeight <= 0.0) return;

    for (int i = 0; i < _bubbles.length; i++) {
      final b = _bubbles[i];
      final x = b.xRatio * size.x + math.sin(time * 2.0 + i) * 1.5;
      final double y = size.y -
          ((b.yRatio + time * 0.22 * b.speed * speedMultiplier) % 1.0) *
              totalLiquidHeight;
      if (y > size.y - totalLiquidHeight && y < size.y) {
        canvas.drawCircle(Offset(x, y), b.size, _bubblePaint);
      }
    }
  }

  void _renderHighlights(Canvas outerCanvas) {
    if (_highlightPicture == null ||
        _highlightW != size.x ||
        _highlightH != size.y) {
      _highlightPicture?.dispose();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final sheenPaint1 = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.white.withValues(alpha: 0.3),
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0.0, 0.5, 1.0],
        ).createShader(Rect.fromLTWH(3.5, 4, 8, size.y - 8));
      canvas.drawRect(Rect.fromLTWH(3.5, 4, 8, size.y - 8), sheenPaint1);

      final sheenPaint2 = Paint()..color = Colors.white.withValues(alpha: 0.08);
      canvas.drawRect(
        Rect.fromLTWH(size.x - 5.5, 4, 2.5, size.y - 8),
        sheenPaint2,
      );
      _highlightPicture = recorder.endRecording();
      _highlightW = size.x;
      _highlightH = size.y;
    }
    outerCanvas.drawPicture(_highlightPicture!);
  }

  void _renderIceFrostOverlay(Canvas outerCanvas) {
    if (_frostPicture == null || _frostW != size.x || _frostH != size.y) {
      _frostPicture?.dispose();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      _paintIceFrostOverlay(canvas);
      _frostPicture = recorder.endRecording();
      _frostW = size.x;
      _frostH = size.y;
    }
    outerCanvas.drawPicture(_frostPicture!);
  }

  void _paintIceFrostOverlay(Canvas canvas) {
    // 1. Frosted ice glass depth gradient & specular sheen
    final glassIcePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0x66E0F7FA),
          const Color(0x2280DEEA),
          const Color(0x88B2EBF2),
          const Color(0x44E0F7FA),
        ],
        stops: const [0.0, 0.35, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), glassIcePaint);

    // 2. Realistic Procedural Ice Crack Patterns
    final crackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    final crackGlowPaint = Paint()
      ..color = const Color(0xFFE0F7FA).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

    final random = math.Random(bubbleSeed + 101);

    for (int i = 0; i < 4; i++) {
      final startX = random.nextDouble() * (size.x - 12) + 6;
      final startY = random.nextDouble() * (size.y - 20) + 10;
      final Path crackPath = Path()..moveTo(startX, startY);

      double cx = startX;
      double cy = startY;
      int branches = random.nextInt(3) + 3;

      for (int b = 0; b < branches; b++) {
        final angle = (random.nextDouble() * math.pi * 2);
        final len = random.nextDouble() * 12.0 + 8.0;
        cx += math.cos(angle) * len;
        cy += math.sin(angle) * len;
        cx = cx.clamp(4.0, size.x - 4.0);
        cy = cy.clamp(4.0, size.y - 4.0);
        crackPath.lineTo(cx, cy);

        // Sub-branch crack
        if (random.nextBool()) {
          final subAngle = angle + (random.nextBool() ? 0.6 : -0.6);
          final subLen = len * 0.6;
          final subX = (cx + math.cos(subAngle) * subLen).clamp(4.0, size.x - 4.0);
          final subY = (cy + math.sin(subAngle) * subLen).clamp(4.0, size.y - 4.0);
          crackPath.moveTo(cx, cy);
          crackPath.lineTo(subX, subY);
          crackPath.moveTo(cx, cy);
        }
      }

      canvas.drawPath(crackPath, crackGlowPaint);
      canvas.drawPath(crackPath, crackPaint);
    }

    // 3. Corner & Edge Ice Vignette (Frosted Rim Crystallization)
    final vignettePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.85,
        colors: [
          Colors.transparent,
          const Color(0x40E0F7FA),
          const Color(0xBA80DEEA),
        ],
        stops: const [0.55, 0.82, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), vignettePaint);

    // 4. Fine Frost Crystal Sparkles (Star/Hexagon Points)
    final sparklePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final glowSparklePaint = Paint()
      ..color = const Color(0xFF80DEEA).withValues(alpha: 0.6)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

    for (int i = 0; i < 7; i++) {
      final sx = random.nextDouble() * (size.x - 10) + 5;
      final sy = random.nextDouble() * (size.y - 14) + 7;
      final radius = random.nextDouble() * 1.8 + 1.0;

      canvas.drawCircle(Offset(sx, sy), radius + 1.5, glowSparklePaint);
      canvas.drawCircle(Offset(sx, sy), radius, sparklePaint);

      // Star cross flare
      final Path flarePath = Path()
        ..moveTo(sx - radius * 2.5, sy)
        ..lineTo(sx + radius * 2.5, sy)
        ..moveTo(sx, sy - radius * 2.5)
        ..lineTo(sx, sy + radius * 2.5);
      final flarePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawPath(flarePath, flarePaint);
    }

    // 5. Elegant Frosted Glass Sheen Stripe
    final sheenPath = Path()
      ..moveTo(2, 0)
      ..lineTo(size.x * 0.45, 0)
      ..lineTo(0, size.y * 0.8)
      ..close();
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.05),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
    canvas.drawPath(sheenPath, sheenPaint);
  }
}

class ActivePourAnimation {
  ActivePourAnimation({
    required this.fromComponent,
    required this.toComponent,
    required this.color,
    required this.pourCount,
    this.duration = 0.65,
  });

  final TubeComponent fromComponent;
  final TubeComponent toComponent;
  final Color color;
  final int pourCount;
  final double duration;

  double elapsed = 0.0;

  void reset() {
    fromComponent.isAnimatingSource = false;
    fromComponent.animationProgress = 0.0;
    toComponent.isAnimatingTarget = false;
    toComponent.animationProgress = 0.0;
    toComponent.animatingColor = null;
  }

  bool update(double dt) {
    elapsed += dt;
    final progress = (elapsed / duration).clamp(0.0, 1.0);
    final easedProgress = Curves.easeInOutCubic.transform(progress);

    fromComponent.isAnimatingSource = true;
    fromComponent.animationProgress = easedProgress;
    fromComponent.animatingPourCount = pourCount;

    toComponent.isAnimatingTarget = true;
    toComponent.animationProgress = easedProgress;
    toComponent.animatingColor = color;
    toComponent.animatingPourCount = pourCount;

    return elapsed >= duration;
  }
}

class GameParticle {
  GameParticle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.life,
    required this.maxLife,
    required this.angle,
    required this.spinSpeed,
    required this.isStar,
  });

  Vector2 position;
  Vector2 velocity;
  Color color;
  double size;
  double life;
  double maxLife;
  double angle;
  double spinSpeed;
  bool isStar;
}

class TapRipple {
  TapRipple({
    required this.position,
    required this.radius,
    required this.maxRadius,
    required this.life,
    required this.maxLife,
    required this.color,
  });

  Vector2 position;
  double radius;
  double maxRadius;
  double life;
  double maxLife;
  Color color;
}
