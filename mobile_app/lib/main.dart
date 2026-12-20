import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// SmartRide palette: flat colours only.
class C {
  static const paper = Color(0xFFF1EEE6), card = Color(0xFFFAF8F3), ink = Color(0xFF15181D);
  static const mute = Color(0xFF5E6470), line = Color(0xFFD8D3C6);
  static const sig = Color(0xFFE8431A), road = Color(0xFFF2B705), ok = Color(0xFF1F8A4C);
}

void main() => runApp(const SmartRideApp());

class SmartRideApp extends StatelessWidget {
  const SmartRideApp({super.key});
  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    return MaterialApp(
      title: 'SmartRide',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: C.paper,
        colorScheme: ColorScheme.fromSeed(seedColor: C.sig, surface: C.paper),
        fontFamily: 'Roboto',
        textTheme: const TextTheme(bodyMedium: TextStyle(color: C.ink)),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Simulation values. Replace with GET /vehicles/SMR001/location when the device is live.
  static const limit = 50.0, tolerance = 3.0;
  static const feed = [38.0, 42, 47, 51, 54, 49, 44, 41, 46, 52, 56, 48];
  double speed = 0;
  int i = 0, tab = 0;
  bool armed = false, helmet = false;
  Timer? t;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 600), _tick);
    t = Timer.periodic(const Duration(seconds: 2), (_) => _tick());
  }

  void _tick() { if (mounted) setState(() => speed = feed[i++ % feed.length].toDouble()); }
  @override
  void dispose() { t?.cancel(); super.dispose(); }

  bool get over => speed > limit + tolerance;

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      _gauge(),
      _tile('Security mode', armed ? 'Armed. Watching for movement and tamper.' : 'Disarmed. Arm it when you park.',
          Switch(value: armed, activeColor: C.ok, onChanged: (v) { HapticFeedback.mediumImpact(); setState(() => armed = v); })),
      _tile('Helmet reminder', helmet ? 'Confirmed for this trip.' : 'Self-confirm before you ride.',
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: helmet ? C.ok : C.ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () { HapticFeedback.selectionClick(); setState(() => helmet = true); },
            child: Text(helmet ? 'Confirmed' : "I'm wearing it"))),
      _tile('Route planner', 'Preferred speed 40, legal limit 50. The legal limit wins.', const Icon(Icons.alt_route, color: C.mute)),
      _tile('Emergency · experimental', 'Possible crash starts a cancel window before family is alerted.', const Icon(Icons.shield_outlined, color: C.mute)),
      _tile('Road conditions', 'Aggregated hotspots. Confidence appears after calibration.', const Icon(Icons.map_outlined, color: C.mute)),
    ];
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
          _Reveal(0, Row(children: [
            Container(width: 10, height: 10, decoration: const BoxDecoration(color: C.ok, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            const Text('DEVICE ONLINE · SMR001', style: TextStyle(fontSize: 12, letterSpacing: 1.2, color: C.mute, fontWeight: FontWeight.w600)),
          ])),
          const SizedBox(height: 14),
          _Reveal(1, const Text('Your vehicle,\nwatching over you.',
              style: TextStyle(fontSize: 38, height: 1.02, fontWeight: FontWeight.w900, letterSpacing: -1.4, color: C.ink))),
          const SizedBox(height: 22),
          for (var n = 0; n < cards.length; n++) ...[_Reveal(n + 2, cards[n]), const SizedBox(height: 12)],
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: C.card, indicatorColor: C.road, selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.speed), label: 'Live'),
          NavigationDestination(icon: Icon(Icons.route), label: 'Routes'),
          NavigationDestination(icon: Icon(Icons.notifications_none), label: 'Alerts'),
          NavigationDestination(icon: Icon(Icons.group_outlined), label: 'Family'),
        ],
      ),
    );
  }

  Widget _gauge() => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: C.ink, borderRadius: BorderRadius.circular(22)),
        child: Column(children: [
          SizedBox(
            height: 170,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: speed / 80), duration: const Duration(milliseconds: 900), curve: Curves.easeOutCubic,
              builder: (_, v, __) => CustomPaint(
                painter: _Arc(v, over),
                child: Align(alignment: const Alignment(0, .55), child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('${(v * 80).round()}', style: const TextStyle(fontFamily: 'monospace', fontSize: 64, height: 1, fontWeight: FontWeight.w600, color: C.paper)),
                  const Text('km/h', style: TextStyle(color: Color(0x99F1EEE6))),
                ])),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Limit 50 · buzzer at +3', style: TextStyle(color: Color(0x99F1EEE6), fontSize: 13)),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: over ? const Color(0xFF4A2118) : const Color(0xFF243A2D), borderRadius: BorderRadius.circular(99)),
              child: Text(over ? 'Over limit' : 'Within limit', style: TextStyle(color: over ? const Color(0xFFFF9C7F) : const Color(0xFF7FE0A4), fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ]),
        ]),
      );

  Widget _tile(String title, String body, Widget trailing) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: C.line)),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, letterSpacing: -.3)),
            const SizedBox(height: 4),
            AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: Text(body, key: ValueKey(body), style: const TextStyle(color: C.mute, fontSize: 14, height: 1.35))),
          ])),
          const SizedBox(width: 12),
          trailing,
        ]),
      );
}

class _Arc extends CustomPainter {
  final double v; final bool over;
  _Arc(this.v, this.over);
  @override
  void paint(Canvas c, Size s) {
    final r = Rect.fromCircle(center: Offset(s.width / 2, s.height * .92), radius: math.min(s.width / 2, s.height) * .88);
    final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 14..color = const Color(0xFF2B3038);
    c.drawArc(r, math.pi, math.pi, false, p);
    c.drawArc(r, math.pi, math.pi * v.clamp(0, 1), false, p..color = over ? C.sig : C.road);
  }
  @override
  bool shouldRepaint(_Arc o) => o.v != v || o.over != over;
}

// Staggered fade and slide-up on first build.
class _Reveal extends StatelessWidget {
  final int index; final Widget child;
  const _Reveal(this.index, this.child);
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1), duration: Duration(milliseconds: 500 + index * 90), curve: Curves.easeOutCubic,
        builder: (_, v, c) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: c)),
        child: child,
      );
}
