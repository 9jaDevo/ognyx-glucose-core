part of 'main.dart';

class _Plot extends CustomPainter {
  _Plot(this.gap, this.bins, this.hour);
  final int gap;
  final List<ProfileBin>? bins;
  final int hour;
  static const left = 28.0;
  static const right = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width - left - right;
    final bottom = size.height - 30;
    final plot = Rect.fromLTRB(left, 12, size.width - right, bottom);
    double y(double v) => bottom - (v - 2) / 10 * plot.height;
    double x(int index, int last) => left + width * index / last;
    void line(Offset a, Offset b, Color c, [double stroke = 1]) =>
        canvas.drawLine(
          a,
          b,
          Paint()
            ..color = c
            ..strokeWidth = stroke,
        );
    void label(String text, double dx, double dy) {
      final t = TextPainter(
        text: TextSpan(
          text: text,
          style: const TextStyle(
            color: _hint,
            fontFamily: 'Roboto',
            fontSize: 12,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(
        canvas,
        Offset(
          (dx - t.width / 2).clamp(0, size.width - t.width),
          dy - t.height / 2,
        ),
      );
      t.dispose();
    }

    final profile = bins;
    if (profile == null) {
      canvas.drawRect(
        Rect.fromLTRB(left, y(limits.upper), plot.right, y(limits.lower)),
        Paint()..color = const Color(0xff133739),
      );
    }
    for (final tick in [2, 4, 6, 8, 10, 12]) {
      final dy = y(tick.toDouble());
      line(Offset(left, dy), Offset(plot.right, dy), const Color(0xff30465c));
      label('$tick', 10, dy);
    }
    if (profile == null) {
      final readings = sample.readings;
      int minute(GlucoseReading r) => r.atUtc.difference(start).inMinutes;
      for (var i = 0; i < readings.length; i++) {
        final r = readings[i];
        final v = r.mmolL;
        final c = v < limits.lower || v > limits.upper ? _amber : _mint;
        final point = Offset(x(minute(r), 25), y(v));
        if (i + 1 < readings.length) {
          final end = minute(readings[i + 1]);
          final stop = x(end, 25);
          if (end - minute(r) <= gap) {
            line(point, Offset(stop, point.dy), c, 3);
          } else {
            final box = Rect.fromLTRB(point.dx, plot.top, stop, plot.bottom);
            canvas.save();
            canvas.clipRect(box);
            for (double h = box.left - box.height; h < stop; h += 9) {
              line(
                Offset(h, box.bottom),
                Offset(h + box.height, box.top),
                const Color(0x558798aa),
              );
            }
            canvas.restore();
          }
        }
        canvas.drawCircle(point, 6, Paint()..color = _panel);
        canvas.drawCircle(point, 4, Paint()..color = c);
      }
      for (final m in [0, 5, 10, 15, 20, 25]) {
        label(m == 25 ? '25 min' : '$m', x(m, 25), bottom + 17);
      }
    } else {
      Offset point(int i, double Function(GlucosePercentiles) getValue) =>
          Offset(x(i, 23), y(getValue(profile[i].percentiles!)));
      void band(
        double Function(GlucosePercentiles) low,
        double Function(GlucosePercentiles) high,
        Color color,
      ) {
        final path = Path()
          ..addPolygon([
            for (var i = 0; i < 24; i++) point(i, low),
            for (var i = 23; i >= 0; i--) point(i, high),
          ], true);
        canvas.drawPath(path, Paint()..color = color);
      }

      band((p) => p.p05, (p) => p.p95, const Color(0xff345675));
      band((p) => p.p25, (p) => p.p75, const Color(0xff568bb7));
      Offset median(int i) => point(i, (p) => p.p50);
      for (var i = 1; i < 24; i++) {
        line(median(i - 1), median(i), _mint, 3);
      }
      line(
        Offset(x(hour, 23), plot.top),
        Offset(x(hour, 23), bottom),
        Colors.white70,
      );
      canvas.drawCircle(median(hour), 5, Paint()..color = Colors.white);
      for (final i in [0, 6, 12, 18, 23]) {
        label(_clock(i), x(i, 23), bottom + 17);
      }
    }
  }

  @override
  bool shouldRepaint(_Plot old) =>
      gap != old.gap || hour != old.hour || bins != old.bins;
}
