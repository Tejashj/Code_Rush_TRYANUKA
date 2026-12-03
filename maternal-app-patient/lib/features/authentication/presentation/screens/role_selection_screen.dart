import 'package:chiguru_app_interface/core/widgets/chiguru_clay_kit.dart';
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
    return ChiguruClayScaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        children: [
          _WelcomePage(
            title: 'Welcome to',
            highlight: 'chiguru',
            subtitle: 'Your intelligent maternal\nhealth & wellness companion.',
            ctaLabel: 'Continue as Mother',
            accentColor: ChiguruTheme.emeraldPrimary,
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
            accentColor: ChiguruTheme.terracottaAccent,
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
  final Color accentColor;
  final VoidCallback onCta;
  final VoidCallback onSignIn;
  final String imagePath;
  final int currentPage;
  final int totalPages;
  final String swipeHint;

  const _WelcomePage({
    required this.title,
    required this.highlight,
    required this.subtitle,
    required this.ctaLabel,
    required this.accentColor,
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
    final dark = ChiguruClay.isDark(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            ChiguruClayCard(
              radius: 22,
              padding: const EdgeInsets.all(10),
              tint: accentColor,
              child: Image.asset(
                'assets/logo-icons/logo.png',
                width: 52,
                height: 52,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: dark ? Colors.white : ChiguruTheme.inkPrimary,
                  height: 1.2,
                ),
                children: [
                  TextSpan(text: '$title\n'),
                  TextSpan(
                    text: highlight,
                    style: TextStyle(color: accentColor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: dark
                    ? Colors.white.withValues(alpha: 0.72)
                    : ChiguruTheme.inkSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            Expanded(
              child: ChiguruClayCard(
                radius: 32,
                padding: const EdgeInsets.all(20),
                tint: accentColor,
                child: Center(
                  child: SvgPicture.asset(
                    imagePath,
                    width: size.width * 0.64,
                    height: size.width * 0.64,
                    fit: BoxFit.contain,
                  ),
                ),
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
                          ? accentColor
                          : accentColor.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  swipeHint,
                  style: TextStyle(
                    fontSize: 12,
                    color: ChiguruTheme.inkSecondary.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ChiguruClayButton(
              label: ctaLabel,
              icon: Icons.arrow_forward_rounded,
              color: accentColor,
              expanded: true,
              padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 20),
              onPressed: onCta,
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: onSignIn,
              child: RichText(
                text: TextSpan(
                  text: 'Already have an account? ',
                  style: TextStyle(
                    fontSize: 14,
                    color: dark
                        ? Colors.white.withValues(alpha: 0.72)
                        : ChiguruTheme.inkSecondary,
                  ),
                  children: const [
                    TextSpan(
                      text: 'Sign In.',
                      style: TextStyle(
                        color: ChiguruTheme.terracottaAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
          ],
        ),
      ),
    );
  }
}
