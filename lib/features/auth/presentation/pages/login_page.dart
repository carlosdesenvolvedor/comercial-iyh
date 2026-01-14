
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/presentation/layout/app_shell.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late AnimationController _glitchController;
  
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isConnecting = false;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _glitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    _glitchController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    setState(() => _isConnecting = true);
    
    // Simulate "System Connection"
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const AppShell(
            title: 'Dashboard',
            child: DashboardPage(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Hex Grid
          const Positioned.fill(child: _HexGridBackground()),
          
          // Rotating HUD Circles
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _rotationController,
              builder: (context, child) {
                return CustomPaint(
                  painter: _HudPainter(
                    rotation: _rotationController.value,
                    pulse: _pulseController.value,
                  ),
                );
              },
            ),
          ),

          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Container(
                width: 400,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(
                    color: const Color(0xFF00FBFF).withOpacity(0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00FBFF).withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo / Title
                    _GlitchTitle(animation: _glitchController),
                    const SizedBox(height: 8),
                    Text(
                      'IN YOUR HANDS SYSTEM v2.0',
                      style: TextStyle(
                        color: const Color(0xFF00FBFF).withOpacity(0.7),
                        fontSize: 10,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Inputs
                    _FuturisticTextField(
                      controller: _usernameController,
                      label: 'IDENTIFICAÇÃO',
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 24),
                    _FuturisticTextField(
                      controller: _passwordController,
                      label: 'CHAVE DE ACESSO',
                      icon: Icons.vpn_key_outlined,
                      isPassword: true,
                    ),
                    const SizedBox(height: 48),

                    // Login Button
                    _FuturisticButton(
                      onPressed: _isConnecting ? null : _handleLogin,
                      isLoading: _isConnecting,
                      label: 'INICIAR SESSÃO',
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Decorative Elements
          const Positioned(
            top: 40,
            left: 40,
            child: _SideIndicator(isLeft: true),
          ),
          const Positioned(
            bottom: 40,
            right: 40,
            child: _SideIndicator(isLeft: false),
          ),
          
          // Bottom Stats
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'ENCRYPTED CONNECTION ESTABLISHED // PORT 8080 active',
                style: TextStyle(
                  color: Colors.green.withOpacity(0.5),
                  fontSize: 8,
                  fontFamily: 'Courier',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HexGridBackground extends StatelessWidget {
  const _HexGridBackground();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GridPainter(),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF00FBFF).withOpacity(0.05)
      ..strokeWidth = 1;

    const spacing = 40.0;
    for (double i = 0; i < size.width; i += spacing) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += spacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HudPainter extends CustomPainter {
  final double rotation;
  final double pulse;

  _HudPainter({required this.rotation, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = const Color(0xFF00FBFF).withOpacity(0.2 + (pulse * 0.1))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Outer Ring
    canvas.drawCircle(center, 300, paint);
    
    // Rotating Dashed Ring
    final dashPaint = Paint()
      ..color = const Color(0xFF00FBFF).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    double startAngle = rotation * 2 * math.pi;
    for (int i = 0; i < 8; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: 280),
        startAngle + (i * math.pi / 4),
        math.pi / 8,
        false,
        dashPaint,
      );
    }

    // Inner pulsing ring
    final pulsePaint = Paint()
      ..color = const Color(0xFF00FBFF).withOpacity(0.1 + (pulse * 0.2))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10 * pulse;
    canvas.drawCircle(center, 240, pulsePaint);
  }

  @override
  bool shouldRepaint(covariant _HudPainter oldDelegate) => 
      oldDelegate.rotation != rotation || oldDelegate.pulse != pulse;
}

class _GlitchTitle extends StatelessWidget {
  final Animation<double> animation;
  const _GlitchTitle({required this.animation});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Stack(
          children: [
            Text(
              'IYH',
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w900,
                color: const Color(0xFF00FBFF),
                letterSpacing: 8,
                shadows: [
                  Shadow(
                    offset: Offset(animation.value * 2, 0),
                    color: Colors.red.withOpacity(0.5),
                    blurRadius: 2,
                  ),
                  Shadow(
                    offset: Offset(-animation.value * 2, 0),
                    color: Colors.blue.withOpacity(0.5),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FuturisticTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool isPassword;

  const _FuturisticTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.isPassword = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF00FBFF),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPassword,
          style: const TextStyle(color: Colors.white, letterSpacing: 2),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF00FBFF), size: 18),
            filled: true,
            fillColor: const Color(0xFF00FBFF).withOpacity(0.05),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF00FBFF), width: 0.5),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF00FBFF), width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _FuturisticButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final String label;

  const _FuturisticButton({
    required this.onPressed,
    required this.isLoading,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            color: isLoading ? Colors.grey : const Color(0xFF00FBFF).withOpacity(0.2),
            border: Border.all(color: const Color(0xFF00FBFF), width: 2),
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Color(0xFF00FBFF),
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF00FBFF),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _SideIndicator extends StatelessWidget {
  final bool isLeft;
  const _SideIndicator({required this.isLeft});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLeft)
          Container(
            width: 4,
            height: 100,
            color: const Color(0xFF00FBFF),
          ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: isLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Text(
              isLeft ? 'SECTOR_A1' : 'SECURITY_LEVEL_5',
              style: const TextStyle(color: Color(0xFF00FBFF), fontSize: 10),
            ),
            Container(
              width: 150,
              height: 1,
              color: const Color(0xFF00FBFF).withOpacity(0.3),
            ),
            const Text(
              'SCANNING FOR BIOMETRICS...',
              style: TextStyle(color: Colors.white24, fontSize: 8),
            ),
          ],
        ),
        if (!isLeft) ...[
          const SizedBox(width: 12),
          Container(
            width: 4,
            height: 100,
            color: const Color(0xFF00FBFF),
          ),
        ]
      ],
    );
  }
}
