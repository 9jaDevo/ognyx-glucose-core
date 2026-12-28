import 'package:flutter/material.dart';
import 'package:ognyx_glucose_core/ognyx_glucose_core.dart';
import 'data.dart';
import 'links_stub.dart' if (dart.library.js_interop) 'links_web.dart';

part 'plot.dart';

const _mint = Color(0xff54e4c3);
const _ink = Color(0xff081522);
const _panel = Color(0xff102337);
const _hint = Color(0xffb3c9de);
const _blue = Color(0xff81bafa);
const _amber = Color(0xffffba7b);
const _repo = 'https://github.com/OgnjenObradovic/ognyx-glucose-core';

void main() => runApp(const Explorer());

class Explorer extends StatelessWidget {
  const Explorer({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Glucose explorer · Ognyx Glucose Core',
    theme: ThemeData(
      brightness: Brightness.dark,
      fontFamily: 'Roboto',
      colorScheme: const ColorScheme.dark(
        primary: _mint,
        onPrimary: _ink,
        surface: _panel,
      ),
      scaffoldBackgroundColor: _ink,
      sliderTheme: const SliderThemeData(
        trackHeight: 5,
        inactiveTrackColor: Color(0xff385269),
      ),
    ),
    home: const _Dashboard(),
  );
}

class _Dashboard extends StatefulWidget {
  const _Dashboard();
  @override
  State<_Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<_Dashboard> {
  bool daily = false;
  int gap = 5;
  int days = 14;
  int hour = 14;
  final summary = sample.summarize(limits)!;

  Widget _metric(String value, String label, Color color, bool compact) =>
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: compact ? 29 : 40,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(color: _hint, fontSize: compact ? 13 : 15),
            ),
          ],
        ),
      );

  Widget _tab(String name, bool showProfile) => Expanded(
    child: Semantics(
      selected: daily == showProfile,
      child: TextButton(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 5),
          backgroundColor: daily == showProfile ? _mint : Colors.transparent,
          foregroundColor: daily == showProfile ? _ink : _hint,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onPressed: () => setState(() => daily = showProfile),
        child: Text(name),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final time = sample.timeInRange(
      limits,
      startUtc: start,
      endUtc: start.add(const Duration(minutes: 25)),
      maxGap: Duration(minutes: gap),
    );
    final bins = daily ? profile(days) : null;
    final band = bins?[hour].percentiles;
    final covered = time.covered.inMinutes;
    final missing = time.missing.inMinutes;
    final title = daily ? 'Daily profile' : 'Time in range';
    final explanation = daily
        ? 'At ${_clock(hour)} UTC, the median is ${band!.p50.toStringAsFixed(2)} mmol/L. Each day contributes one value to this hourly bin.'
        : covered == 0
        ? 'No two readings are close enough. Time in range is unknown, even though three of five samples are in range.'
        : '${time.inRange.inMinutes} of $covered covered minutes are in range. '
              '${missing == 0 ? "The 13-minute gap now counts as time above range because the earlier reading was 11.0 mmol/L." : "$missing minutes are unknown. Intervals longer than $gap minutes are excluded entirely."}';
    final inset = compact ? 14.0 : 30.0;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  inset,
                  compact ? 18 : 32,
                  inset,
                  32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'OGNYX',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                            color: _mint,
                          ),
                        ),
                        if (!compact)
                          const Text(
                            '   /   Glucose Core',
                            style: TextStyle(color: _hint, fontSize: 16),
                          ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xff153440),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                                vertical: 7,
                              ),
                              child: const Text(
                                'Synthetic data',
                                style: TextStyle(
                                  color: _mint,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 18 : 28),
                    Text(
                      'Glucose explorer',
                      style: TextStyle(
                        fontSize: compact ? 31 : 44,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1.3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      daily
                          ? 'How do the hourly bands change as you add days?'
                          : 'How much of a 25-minute window can five readings explain?',
                      style: TextStyle(
                        color: _hint,
                        fontSize: compact ? 15 : 18,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      constraints: const BoxConstraints(maxWidth: 360),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _panel,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          _tab('Time in range', false),
                          _tab('Daily profile', true),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(inset),
                      decoration: BoxDecoration(
                        color: _panel,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: daily
                                ? [
                                    _metric(
                                      '${band!.p05.toStringAsFixed(2)}',
                                      'P05',
                                      _blue,
                                      compact,
                                    ),
                                    _metric(
                                      '${band.p50.toStringAsFixed(2)}',
                                      'Median',
                                      _mint,
                                      compact,
                                    ),
                                    _metric(
                                      '${band.p95.toStringAsFixed(2)}',
                                      'P95',
                                      _blue,
                                      compact,
                                    ),
                                  ]
                                : [
                                    _metric(
                                      _percent(summary.percentages.inRange),
                                      'Samples in range',
                                      Colors.white,
                                      compact,
                                    ),
                                    _metric(
                                      _percent(time.percentages?.inRange),
                                      'Time in range',
                                      _mint,
                                      compact,
                                    ),
                                    _metric(
                                      _percent(time.coveragePercent),
                                      'Coverage',
                                      _blue,
                                      compact,
                                    ),
                                  ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            daily
                                ? 'mmol/L   ·   ${_clock(hour)} UTC'
                                : 'mmol/L   ·   Target 3.9–10.0',
                            style: const TextStyle(color: _hint),
                          ),
                          Semantics(
                            label: daily
                                ? 'Hourly profile at ${_clock(hour)} UTC. $explanation'
                                : '$title. Readings 3.5, 6, 11, 8 and 7 at 0, 2, 7, 20 and 25 minutes. $explanation',
                            child: SizedBox(
                              height: compact ? 180 : 212,
                              child: LayoutBuilder(
                                builder: (context, box) => GestureDetector(
                                  onTapDown: daily
                                      ? (event) {
                                          final x =
                                              (event.localPosition.dx -
                                                  _Plot.left) /
                                              (box.maxWidth -
                                                  _Plot.left -
                                                  _Plot.right);
                                          setState(
                                            () => hour = (23 * x).round().clamp(
                                              0,
                                              23,
                                            ),
                                          );
                                        }
                                      : null,
                                  child: CustomPaint(
                                    painter: _Plot(gap, bins, hour),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Wrap(
                            spacing: 18,
                            runSpacing: 6,
                            children: daily
                                ? [
                                    _key(_mint, 'Median'),
                                    _key(_blue, 'P25–P75'),
                                    _key(const Color(0xff5981a9), 'P05–P95'),
                                  ]
                                : [
                                    _key(_mint, 'In range'),
                                    _key(_amber, 'Outside'),
                                    _key(const Color(0xff8798aa), 'Unknown'),
                                  ],
                          ),
                          const SizedBox(height: 14),
                          const Divider(color: Color(0xff30465c)),
                          if (daily)
                            _control(
                              'Hour (UTC)',
                              _clock(hour),
                              hour,
                              0,
                              23,
                              (n) => setState(() => hour = n),
                            ),
                          _control(
                            daily ? 'Days included' : 'Maximum gap',
                            daily ? '$days of 14' : '$gap min',
                            daily ? days : gap,
                            1,
                            daily ? 14 : 15,
                            (n) => setState(() {
                              if (daily) {
                                days = n;
                              } else {
                                gap = n;
                              }
                            }),
                          ),
                          if (!daily)
                            Wrap(
                              spacing: 6,
                              children: [
                                for (final n in [1, 2, 5, 13])
                                  ChoiceChip(
                                    label: Text('$n min'),
                                    selected: gap == n,
                                    showCheckmark: false,
                                    onSelected: (_) => setState(() => gap = n),
                                  ),
                              ],
                            ),
                          const SizedBox(height: 8),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              explanation,
                              style: const TextStyle(
                                color: Color(0xffdeefff),
                                height: 1.5,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      children: [
                        TextButton(
                          onPressed: () =>
                              visit('$_repo/blob/main/doc/time-in-range.md'),
                          child: const Text('Read the article'),
                        ),
                        TextButton(
                          onPressed: () => visit('$_repo/discussions'),
                          child: const Text('Give feedback'),
                        ),
                        TextButton(
                          onPressed: () => visit(_repo),
                          child: const Text('GitHub'),
                        ),
                        TextButton(
                          onPressed: () => visit(
                            'https://pub.dev/packages/ognyx_glucose_core',
                          ),
                          child: const Text('pub.dev'),
                        ),
                      ],
                    ),
                    const Text(
                      'Educational example only. No personal data or medical advice.',
                      style: TextStyle(color: _hint, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _control(
    String label,
    String value,
    int n,
    int low,
    int high,
    ValueChanged<int> change,
  ) => Column(
    children: [
      const SizedBox(height: 8),
      SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
            ),
            Text(
              value,
              style: const TextStyle(
                color: _mint,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      Semantics(
        label: label,
        child: Slider(
          value: n.toDouble(),
          min: low.toDouble(),
          max: high.toDouble(),
          divisions: high - low,
          semanticFormatterCallback: (_) => value,
          onChanged: (v) => change(v.round()),
        ),
      ),
    ],
  );
  Widget _key(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: _hint, fontSize: 13)),
    ],
  );
}

String _percent(double? n) =>
    n == null ? 'N/A' : '${n.toStringAsFixed(n == n.round() ? 0 : 1)}%';
String _clock(int h) => '${h.toString().padLeft(2, '0')}:00';
