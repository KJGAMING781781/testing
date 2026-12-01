import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const JarvisApp());
}

class JarvisApp extends StatelessWidget {
  const JarvisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: JarvisHome(),
    );
  }
}

class JarvisHome extends StatefulWidget {
  const JarvisHome({super.key});

  @override
  State<JarvisHome> createState() => _JarvisHomeState();
}

class _JarvisHomeState extends State<JarvisHome>
    with TickerProviderStateMixin {

  late AnimationController rotation;
  late AnimationController pulse;
  late AnimationController wave;

  final TextEditingController input = TextEditingController();

  bool listening = false;
  bool menuOpen = false;

  @override
  void initState() {
    super.initState();

    rotation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    wave = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    )..repeat(reverse: true);
  }

  void playMicSound() {
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    rotation.dispose();
    pulse.dispose();
    wave.dispose();
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF03050B),
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned(
            left: 18,
            right: 18,
            bottom: 25,
            child: buildAssistantBar(),
          ),
        ],
      ),
    );
  }

  Widget buildAssistantBar() {
    return AnimatedBuilder(
      animation: Listenable.merge([
        rotation,
        pulse,
        wave,
      ]),
      builder: (context, child) {
        final glow = 0.35 + pulse.value * 0.65;

        return Container(
          height: 76,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF008CFF)
                    .withOpacity(glow * 0.23),
                blurRadius: 35,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: const Color(0xFF8B35FF)
                    .withOpacity(glow * 0.13),
                blurRadius: 45,
                spreadRadius: 1,
              ),
            ],
          ),
          child: CustomPaint(
            painter: EnergyBorderPainter(
              rotation: rotation.value,
              intensity: glow,
              listening: listening,
            ),
            child: Container(
              margin: const EdgeInsets.all(2),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF090F1C),
                borderRadius: BorderRadius.circular(40),
              ),
              child: Row(
                children: [
                  buildMenuButton(),

                  const SizedBox(width: 10),

                  Expanded(
                    child: TextField(
                      controller: input,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                      cursorColor: Colors.cyanAccent,
                      decoration: const InputDecoration(
                        hintText: 'Transmit a command...',
                        hintStyle: TextStyle(
                          color: Colors.white38,
                          fontSize: 13,
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                  ),

                  if (input.text.isNotEmpty)
                    IconButton(
                      onPressed: () {
                        input.clear();
                        setState(() {});
                      },
                      icon: const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.cyanAccent,
                      ),
                    ),

                  buildMicButton(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget buildMenuButton() {
    return GestureDetector(
      onTap: () {
        setState(() {
          menuOpen = !menuOpen;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: menuOpen
              ? const Color(0xFF174B83)
              : Colors.white.withOpacity(0.045),
          border: Border.all(
            color: Colors.cyanAccent.withOpacity(0.35),
          ),
        ),
        child: Icon(
          menuOpen
              ? Icons.close_rounded
              : Icons.grid_view_rounded,
          color: Colors.white70,
          size: 20,
        ),
      ),
    );
  }

  Widget buildMicButton() {
    return GestureDetector(
      onTap: () {
        setState(() {
          listening = !listening;
        });

        playMicSound();
      },
      child: SizedBox(
        width: 49,
        height: 49,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(
              angle: rotation.value * math.pi * 2,
              child: Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    width: 1.5,
                    color: const Color(0xFF00D9FF)
                        .withOpacity(0.65),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyan.withOpacity(
                        listening ? 0.5 : 0.15,
                      ),
                      blurRadius: 15,
                    ),
                  ],
                ),
              ),
            ),

            if (listening)
              CustomPaint(
                size: const Size(36, 36),
                painter: VoiceWavePainter(
                  animation: wave.value,
                ),
              ),

            Icon(
              listening
                  ? Icons.graphic_eq_rounded
                  : Icons.mic_none_rounded,
              size: 23,
              color: listening
                  ? Colors.cyanAccent
                  : Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}

class EnergyBorderPainter extends CustomPainter {
  final double rotation;
  final double intensity;
  final bool listening;

  EnergyBorderPainter({
    required this.rotation,
    required this.intensity,
    required this.listening,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final border = RRect.fromRectAndRadius(
      rect.deflate(1),
      const Radius.circular(40),
    );

    final path = Path()..addRRect(border);

    const colors = [
      Color(0xFF00E5FF),
      Color(0xFF007BFF),
      Color(0xFF573CFF),
      Color(0xFFB13CFF),
      Color(0xFF00AFFF),
    ];

    final gradient = SweepGradient(
      colors: colors,
      transform: GradientRotation(rotation * math.pi * 2),
    );

    final shader = gradient.createShader(rect);

    final glow = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = listening ? 5 : 3
      ..maskFilter = MaskFilter.blur(
        BlurStyle.normal,
        listening ? 13 : 9,
      )
      ..color = Colors.white.withOpacity(intensity);

    canvas.drawPath(path, glow);

    final sharp = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withOpacity(0.8);

    canvas.drawPath(path, sharp);

    final inner = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.cyan.withOpacity(0.2),
          Colors.transparent,
          Colors.purple.withOpacity(0.2),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawRRect(border.deflate(3), inner);
  }

  @override
  bool shouldRepaint(covariant EnergyBorderPainter oldDelegate) {
    return oldDelegate.rotation != rotation ||
        oldDelegate.intensity != intensity ||
        oldDelegate.listening != listening;
  }
}

class VoiceWavePainter extends CustomPainter {
  final double animation;

  VoiceWavePainter({required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.cyanAccent
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final centerY = size.height / 2;

    for (int i = 0; i < 5; i++) {
      final x = size.width * (0.2 + i * 0.15);

      final height = 5 +
          math.sin(animation * math.pi * 2 + i) * 9;

      canvas.drawLine(
        Offset(x, centerY - height),
        Offset(x, centerY + height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant VoiceWavePainter oldDelegate) {
    return oldDelegate.animation != animation;
  }
}
