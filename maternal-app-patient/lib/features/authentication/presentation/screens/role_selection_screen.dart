import 'package:chiguru_app_interface/features/authentication/presentation/screens/patient_login_screen.dart';
import 'package:chiguru_app_interface/features/authentication/presentation/screens/patient_returning_login_screen.dart';
import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const Color _bg = Color(0xFFF2F5F9);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _currentPage = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: [
          _WelcomePage(
            title: 'Welcome to',
            highlight: 'chiguru',
            subtitle: 'Your intelligent maternal\nhealth & wellness companion.',
            ctaLabel: 'Continue as Mother',
            onCta: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    const PatientLoginScreen(role: ChiguruUserRole.patient),
              ),
            ),
            onSignIn: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const PatientReturningLoginScreen(
                    role: ChiguruUserRole.patient),
              ),
            ),
            imagePath: 'assets/images/onboarding.svg',
            currentPage: _currentPage,
            totalPages: 2,
            swipeHint: '← swipe for ASHA Worker',
          ),
          _WelcomePage(
            title: 'Welcome,',
            highlight: 'ASHA Worker',
            subtitle:
                'Support your assigned mothers cohort\nand record rural check-ins offline.',
            ctaLabel: 'Continue as ASHA Worker',
            onCta: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    const PatientLoginScreen(role: ChiguruUserRole.ashaWorker),
              ),
            ),
            onSignIn: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const PatientReturningLoginScreen(
                    role: ChiguruUserRole.ashaWorker),
              ),
            ),
            imagePath: 'assets/images/onboarding_doc.svg',
            currentPage: _currentPage,
            totalPages: 2,
            swipeHint: '← swipe for Mother',
          ),
        ],
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  final String title;
  final String highlight;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onCta;
  final VoidCallback onSignIn;
  final String imagePath;
  final int currentPage;
  final int totalPages;
  final String swipeHint;

  static const Color _navy = Color(0xFF1A2040);
  static const Color _blue = Color(0xFF2563EB);
  static const Color _textSecondary = Color(0xFF6B7280);
  static const Color _signInRed = Color(0xFFE53935);

  const _WelcomePage({
    required this.title,
    required this.highlight,
    required this.subtitle,
    required this.ctaLabel,
    required this.onCta,
    required this.onSignIn,
    required this.imagePath,
    required this.currentPage,
    required this.totalPages,
    required this.swipeHint,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 32),
            Image.asset(
              'assets/logo-icons/logo.png',
              width: 64,
              height: 64,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 24),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: _navy,
                  height: 1.2,
                ),
                children: [
                  TextSpan(text: '$title\n'),
                  TextSpan(
                    text: highlight,
                    style: const TextStyle(color: _blue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: _textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size(size.width - 56, size.width - 56),
                    painter: _BlobPainter(),
                  ),
                  SvgPicture.asset(
                    imagePath,
                    width: size.width * 0.72,
                    height: size.width * 0.72,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...List.generate(
                  totalPages,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == currentPage ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == currentPage
                          ? _blue
                          : _blue.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  swipeHint,
                  style: TextStyle(
                    fontSize: 12,
                    color: _textSecondary.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onCta,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      ctaLabel,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: onSignIn,
              child: RichText(
                text: const TextSpan(
                  text: 'Already have an account? ',
                  style: TextStyle(fontSize: 14, color: _textSecondary),
                  children: [
                    TextSpan(
                      text: 'Sign In.',
                      style: TextStyle(
                        color: _signInRed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  static const Color _blobColor = Color(0xFFFFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _blobColor
      ..style = PaintingStyle.fill;

    final path = Path();
    final w = size.width;
    final h = size.height;

    path.moveTo(w * 0.52, h * 0.05);
    path.cubicTo(w * 0.85, h * 0.05, w * 1.05, h * 0.3, w * 0.95, h * 0.55);
    path.cubicTo(w * 0.85, h * 0.80, w * 0.65, h * 1.0, w * 0.40, h * 0.95);
    path.cubicTo(w * 0.15, h * 0.90, w * -0.05, h * 0.70, w * 0.05, h * 0.45);
    path.cubicTo(w * 0.12, h * 0.20, w * 0.25, h * 0.05, w * 0.52, h * 0.05);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
