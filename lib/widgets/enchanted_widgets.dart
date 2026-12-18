import 'package:flutter/material.dart';
import '../theme/enchanted_theme.dart';

/// ════════════════════════════════════════════════════════════════════════════════
/// Enchanted UI Components
/// Glassmorphic cards, gradient buttons, hero headers, and floating decorations
/// ════════════════════════════════════════════════════════════════════════════════

// ════════════════════════════════════════════════════════════════════════════════
// Hero Header with gradient & glow
// ═════════════════════════════════════════════════════════════════════════════════

class EnchantedHero extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const EnchantedHero({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: EnchantedPrimaryGradient,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: crimson.withOpacity(0.4),
            blurRadius: 24,
            spreadRadius: 2,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.4),
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 15,
                    color: ivory,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// ════════════════════════════════════════════════════════════════════════════════
// Glassmorphic Card
// ════════════════════════════════════════════════════════════════════════════════

class EnchantedCard extends StatelessWidget {
  final Widget child;
  final bool elevated;

  const EnchantedCard({
    super.key,
    required this.child,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withOpacity(elevated ? 0.9 : 0.8),
      elevation: elevated ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: Colors.white.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// ════════════════════════════════════════════════════════════════════════════════
// Glowing Floating Decorations (Blood drops, hearts)
// ═════════════════════════════════════════════════════════════════════════════════

class EnchantedGlowDecorations extends StatefulWidget {
  final Widget child;
  final bool isDark;

  const EnchantedGlowDecorations({
    super.key,
    required this.child,
    required this.isDark,
  });

  @override
  State<EnchantedGlowDecorations> createState() => _EnchantedGlowDecorationsState();
}

class _EnchantedGlowDecorationsState extends State<EnchantedGlowDecorations>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_FloatingParticle> _particles;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    // Pre-generate particles
    _particles = _generateParticles();
  }

  List<_FloatingParticle> _generateParticles() {
    final random = DateTime.now().millisecondsSinceEpoch;
    final particles = <_FloatingParticle>[];

    // Blood drops
    for (int i = 0; i < 5; i++) {
      particles.add(_FloatingParticle(
        type: _ParticleType.bloodDrop,
        x: (i * 0.2 + 0.1) % 1.0,
        y: (i * 0.15 + 0.2) % 1.0,
        speedX: 0.02 + (i * 0.01),
        speedY: 0.01 + (i * 0.008),
        size: 18.0 + (i * 4.0),
        color: crimson.withOpacity(0.12),
        rotationSpeed: 0.0,
      ));
    }

    // Hearts
    for (int i = 0; i < 3; i++) {
      particles.add(_FloatingParticle(
        type: _ParticleType.heart,
        x: 0.8 - (i * 0.2) % 1.0,
        y: 0.1 + (i * 0.25) % 1.0,
        speedX: 0.015 + (i * 0.005),
        speedY: 0.008 + (i * 0.003),
        size: 14.0 + (i * 3.0),
        color: gold.withOpacity(0.1),
        rotationSpeed: 0.5 + (i * 0.2),
      ));
    }

    return particles;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        // Update particle positions
        for (final particle in _particles) {
          particle.update(_controller.value);
        }

        return CustomPaint(
          painter: _GlowPainter(particles: _particles),
          size: Size.infinite,
          child: widget.child,
        );
      },
    );
  }
}

enum _ParticleType { bloodDrop, heart }

class _FloatingParticle {
  final _ParticleType type;
  double x;
  double y;
  final double speedX;
  final double speedY;
  final double size;
  final Color color;
  final double rotationSpeed;
  double rotation = 0;

  _FloatingParticle({
    required this.type,
    required this.x,
    required this.y,
    required this.speedX,
    required this.speedY,
    required this.size,
    required this.color,
    required this.rotationSpeed,
  });

  void update(double animationValue) {
    x += speedX;
    y += speedY * 0.5;
    rotation += rotationSpeed * 0.01;

    // Wrap around
    if (x > 1.2) x = -0.2;
    if (y > 1.2) y = -0.2;
    if (x < -0.2) x = 1.2;
    if (y < -0.2) y = 1.2;
  }
}

class _GlowPainter extends CustomPainter {
  final List<_FloatingParticle> particles;

  _GlowPainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final x = particle.x * size.width;
      final y = particle.y * size.height;
      final paint = Paint()..color = particle.color;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(particle.rotation);

      if (particle.type == _ParticleType.bloodDrop) {
        // Draw blood drop as a circle with a slight tail
        canvas.drawCircle(Offset.zero, particle.size, paint);
      } else {
        // Draw heart using path
        final path = Path();
        path.moveTo(0, particle.size * 0.3);
        path.cubicTo(
          -particle.size, -particle.size * 0.5,
          -particle.size * 1.5, particle.size * 0.2,
          0, particle.size * 1.2,
        );
        path.cubicTo(
          particle.size * 1.5, particle.size * 0.2,
          particle.size, -particle.size * 0.5,
          0, particle.size * 0.3,
        );
        canvas.drawPath(path, paint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// ════════════════════════════════════════════════════════════════════════════════
// Enchanted AppBar
// ═════════════════════════════════════════════════════════════════════════════════

PreferredSizeWidget enchantedAppBar({
  required BuildContext context,
  required String title,
  List<Widget>? actions,
  bool centerTitle = true,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return AppBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    centerTitle: centerTitle,
    leading: isDark ? null : null,
    title: ShaderMask(
      shaderCallback: (bounds) => EnchantedPrimaryGradient.createShader(bounds),
      child: const Text(
        'LifeDrop',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
    ),
    actions: actions,
  );
}

/// ════════════════════════════════════════════════════════════════════════════════
// Enchanted Primary Button
// ════════════════════════════════════════════════════════════════════════════════

class EnchantedButton extends StatelessWidget {
  final void Function()? onPressed;
  final Widget child;
  final bool fullWidth;
  final bool isDark;

  const EnchantedButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.fullWidth = true,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: crimson.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// ════════════════════════════════════════════════════════════════════════════════
// Info Box with glowing border
// ════════════════════════════════════════════════════════════════════════════════

class EnchantedInfoBox extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;

  const EnchantedInfoBox({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.accentColor = gold,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.1),
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: accentColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: slate,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: obsidian,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}