import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LensInformation extends StatefulWidget {
  const LensInformation({super.key, this.active = true});
  final bool active;
  @override
  State<LensInformation> createState() => _LensInformationState();
}

class _LensInformationState extends State<LensInformation> {
  final _buttonKey = GlobalKey();
  final _focus = FocusNode();
  final _group = Object();
  OverlayEntry? _entry;
  Timer? _timer;
  bool _pinned = false;
  @override
  void didUpdateWidget(LensInformation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active) _hide();
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  bool _key(KeyEvent e) {
    if (_entry != null &&
        e is KeyDownEvent &&
        e.logicalKey == LogicalKeyboardKey.escape) {
      _hide(restore: true);
      return true;
    }
    return false;
  }

  void _hide({bool restore = false}) {
    _timer?.cancel();
    _entry?.remove();
    _entry?.dispose();
    _entry = null;
    _pinned = false;
    if (restore) _focus.requestFocus();
    if (mounted) setState(() {});
  }

  void _scheduleHide() {
    _timer?.cancel();
    if (!_pinned) _timer = Timer(const Duration(milliseconds: 180), _hide);
  }

  void _show({bool pin = false}) {
    if (!widget.active) return;
    _timer?.cancel();
    _pinned = _pinned || pin;
    if (_entry != null) return;
    final box = _buttonKey.currentContext!.findRenderObject()! as RenderBox;
    final offset = box.localToGlobal(Offset.zero);
    final screen = MediaQuery.sizeOf(context);
    final width = math.min(460.0, screen.width - 32.0);
    final left = (offset.dx - width / 2).clamp(16.0, screen.width - width - 16);
    final top = (offset.dy + box.size.height + 8)
        .clamp(16.0, math.max(16.0, screen.height - 350));
    _entry = OverlayEntry(
        builder: (context) => Positioned(
            left: left.toDouble(),
            top: top.toDouble(),
            width: width.toDouble(),
            child: TapRegion(
                groupId: _group,
                onTapOutside: (_) => _hide(),
                child: MouseRegion(
                    onEnter: (_) => _timer?.cancel(),
                    onExit: (_) => _scheduleHide(),
                    child: Material(
                        elevation: 12,
                        borderRadius: BorderRadius.circular(12),
                        color:
                            Theme.of(context).colorScheme.surfaceContainerHigh,
                        child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    const Expanded(
                                        child: Text('Is this a fisheye view?',
                                            style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold))),
                                    IconButton(
                                        tooltip: 'Close lens information',
                                        onPressed: () => _hide(restore: true),
                                        icon: const Icon(Icons.close))
                                  ]),
                                  const Text(
                                      'No. This simulation has no lens distortion. Straight lines stay straight, even at the edges.'),
                                  const SizedBox(height: 12),
                                  Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        for (final fish in [false, true])
                                          Expanded(
                                              child: Padding(
                                                  padding:
                                                      const EdgeInsets.all(4),
                                                  child: Column(children: [
                                                    AspectRatio(
                                                        aspectRatio: 1.8,
                                                        child: CustomPaint(
                                                            painter: LensGridPainter(
                                                                fish,
                                                                Theme.of(
                                                                        context)
                                                                    .colorScheme
                                                                    .primary))),
                                                    Text(
                                                        fish
                                                            ? 'Same grid through a fisheye lens'
                                                            : 'Straight grid',
                                                        textAlign:
                                                            TextAlign.center),
                                                  ])))
                                      ])
                                ])))))));
    Overlay.of(context).insert(_entry!);
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    _entry?.remove();
    _entry?.dispose();
    _focus.dispose();
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TapRegion(
      groupId: _group,
      child: MouseRegion(
          onEnter: (_) {
            _timer?.cancel();
            _timer = Timer(const Duration(milliseconds: 180), () => _show());
          },
          onExit: (_) => _scheduleHide(),
          child: Semantics(
              expanded: _entry != null,
              child: IconButton(
                  key: _buttonKey,
                  focusNode: _focus,
                  tooltip: 'Is this a fisheye view?',
                  onPressed: () {
                    if (_pinned) {
                      _hide();
                    } else {
                      _show(pin: true);
                    }
                  },
                  icon: const Icon(Icons.info_outline)))));
}

/// The same plane grid, under rectilinear and equidistant fisheye projection.
class LensGridPainter extends CustomPainter {
  LensGridPainter(this.fisheye, this.color);
  final bool fisheye;
  final Color color;
  Offset project(double x, double y, Size size) {
    final f = (size.height / 2 - 8) / (fisheye ? math.atan(.76) : .76);
    final r = math.sqrt(x * x + y * y);
    final scale = fisheye && r > 0 ? f * math.atan(r) / r : f;
    return Offset(size.width / 2 + x * scale, size.height / 2 + y * scale);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    void line(bool horizontal, double offset, {bool bold = false}) {
      final p = Path();
      for (var j = 0; j <= 40; j++) {
        final u = j / 20 - 1;
        final xy = horizontal
            ? project(1.52 * u, offset, size)
            : project(offset, .76 * u, size);
        if (j == 0) {
          p.moveTo(xy.dx, xy.dy);
        } else {
          p.lineTo(xy.dx, xy.dy);
        }
      }
      canvas.drawPath(
          p,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = color
            ..strokeWidth = bold ? 2.6 : 1);
    }

    for (var i = -4; i <= 4; i++) {
      line(false, .38 * i);
    }
    for (var i = -1; i <= 2; i++) {
      line(true, .38 * i);
    }
    line(true, -.76, bold: true);
    canvas.restore();
  }

  @override
  bool shouldRepaint(LensGridPainter oldDelegate) =>
      oldDelegate.fisheye != fisheye || oldDelegate.color != color;
}
