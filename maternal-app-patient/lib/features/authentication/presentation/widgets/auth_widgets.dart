import 'package:chiguru_shared/chiguru_shared.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────
// Design tokens (aligned to ChiguruTheme + Claymorphism)
// ─────────────────────────────────────────────────
const Color kAuthBg = ChiguruTheme.surfaceLight;
const Color kAuthHeader = ChiguruTheme.emeraldPrimary;
const Color kAuthBlue = ChiguruTheme.emeraldPrimary;
const Color kAuthNavy = ChiguruTheme.inkPrimary;
const Color kAuthGray = ChiguruTheme.inkSecondary;
const Color kAuthWhite = Colors.white;
const Color kAuthRed = ChiguruTheme.terracottaAccent;
const Color kAuthBorder = ChiguruTheme.borderLight;
const Color kAuthFieldBg = Color(0xFFFFFFFF);

// ─────────────────────────────────────────────────
// AuthScaffold — dark navy header + body
// ─────────────────────────────────────────────────
class AuthScaffold extends StatelessWidget {
  final String title;
  final Widget body;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAuthBg,
      body: Column(
        children: [
          // ── Dark navy header ──────────────────────────────
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: kAuthHeader,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(
                  top: 20,
                  bottom: 28,
                  left: 20,
                  right: 20,
                ),
                child: Column(
                  children: [
                    // Back button row
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: kAuthWhite.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: kAuthWhite,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Logo
                    Image.asset(
                      'assets/logo-icons/logo.png',
                      width: 52,
                      height: 52,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 16),

                    // Title
                    Text(
                      title,
                      style: const TextStyle(
                        color: kAuthWhite,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Scrollable body ───────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 28,
              ),
              child: body,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────
// AuthTextField — labelled field matching the design
// ─────────────────────────────────────────────────
class AuthTextField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final IconData prefixIcon;
  final bool isPassword;
  final TextInputType keyboardType;
  final String? hintText;
  final String? helperText;
  final int? maxLength;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final TextCapitalization textCapitalization;

  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.prefixIcon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.hintText,
    this.helperText,
    this.maxLength,
    this.validator,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: kAuthNavy,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          obscureText: widget.isPassword && _obscure,
          keyboardType: widget.keyboardType,
          maxLength: widget.maxLength,
          onChanged: widget.onChanged,
          validator: widget.validator,
          textCapitalization: widget.textCapitalization,
          style: const TextStyle(
            color: kAuthNavy,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: kAuthFieldBg,
            hintText: widget.hintText,
            helperText: widget.helperText,
            counterText: '',
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            prefixIcon: Icon(widget.prefixIcon, color: kAuthGray, size: 20),
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: kAuthGray,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  )
                : null,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kAuthBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kAuthBlue, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kAuthRed),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: kAuthRed, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────
// AuthPrimaryButton
// ─────────────────────────────────────────────────
class AuthPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: kAuthBlue,
          disabledBackgroundColor: kAuthBlue.withOpacity(0.45),
          foregroundColor: kAuthWhite,
          padding: const EdgeInsets.symmetric(vertical: 17),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.add_rounded, size: 20),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────
// AuthDivider — "OR" with side lines
// ─────────────────────────────────────────────────
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: kAuthBorder, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'OR',
            style: TextStyle(
              color: kAuthGray.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1,
            ),
          ),
        ),
        const Expanded(child: Divider(color: kAuthBorder, thickness: 1)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────
// AuthBottomLink — "Don't have an account? Sign Up."
// ─────────────────────────────────────────────────
class AuthBottomLink extends StatelessWidget {
  final String normalText;
  final String linkText;
  final VoidCallback onTap;

  const AuthBottomLink({
    super.key,
    required this.normalText,
    required this.linkText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          style: const TextStyle(fontSize: 14, color: kAuthGray),
          children: [
            TextSpan(text: normalText),
            TextSpan(
              text: linkText,
              style: const TextStyle(
                color: kAuthRed,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────
// AvatarSelector — horizontal scrollable avatar row
// ─────────────────────────────────────────────────
class AvatarSelector extends StatelessWidget {
  final List<String> avatarPaths;
  final int selectedIndex;
  final void Function(int) onSelect;

  const AvatarSelector({
    super.key,
    required this.avatarPaths,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose your Avatar',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: kAuthNavy,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: avatarPaths.length,
            itemBuilder: (context, index) {
              final isSelected = selectedIndex == index;
              return GestureDetector(
                onTap: () => onSelect(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(right: 14),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? kAuthBlue : Colors.transparent,
                      width: 2.5,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: kAuthBlue.withOpacity(0.3),
                              blurRadius: 8,
                              spreadRadius: 1,
                            )
                          ]
                        : null,
                  ),
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: kAuthBlue.withOpacity(0.1),
                    backgroundImage: AssetImage(avatarPaths[index]),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────
// AuthLoadingOverlay
// ─────────────────────────────────────────────────
class AuthLoadingOverlay extends StatelessWidget {
  const AuthLoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: kAuthWhite.withOpacity(0.75),
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(kAuthBlue),
        ),
      ),
    );
  }
}
