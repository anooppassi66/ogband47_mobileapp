import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/auth_layout.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/fade_in_up.dart';
import '../../core/widgets/form_parts.dart';
import '../../core/widgets/ob_button.dart';
import '../../core/widgets/section_header.dart';
import '../auth/data/auth_models.dart';
import '../auth/data/auth_service.dart';

/// My Profile: the signed-in customer's details (`user` from the API) and
/// sign out.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Captured once so the details stay on screen while the sign-out
  // transition plays, after the service has already cleared the user.
  late final AuthUser? _user = AuthScope.of(context).currentUser;

  bool _signingOut = false;

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    await AuthScope.of(context).signOut();
    if (!mounted) return;
    showBrandSnackBar(context, "You've been signed out.");
    _goToSignIn();
  }

  void _goToSignIn() {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) {
      // Reached without a session (shouldn't happen): send to sign-in.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _goToSignIn();
      });
      return const AuthLayout(child: SizedBox.shrink());
    }

    final shoppingFor = user.shoppingFor;
    final memberSince = user.createdAt;

    return AuthLayout(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: BrandLogo()),
          const SizedBox(height: 32),
          const FadeInUp(
            child: SectionHeader(
              eyebrow: 'My Account',
              title: 'My Profile',
              subtitle: 'Your account details and shopping preferences.',
            ),
          ),
          const SizedBox(height: 40),
          FormCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Monogram(name: user.name),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: AppText.heading,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                _Detail(label: 'Email', value: user.email),
                _Detail(
                  label: 'Shopping For',
                  value: shoppingFor == ShoppingFor.unspecified
                      ? 'Not specified'
                      : shoppingFor.label,
                ),
                if (memberSince != null)
                  _Detail(
                    label: 'Member Since',
                    value: _monthYear(memberSince),
                  ),
                const SizedBox(height: 32),
                ObButton(
                  label: 'Sign Out',
                  loadingLabel: 'Signing Out…',
                  variant: ObButtonVariant.outline,
                  loading: _signingOut,
                  onPressed: _signOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', //
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  static String _monthYear(DateTime date) =>
      '${_months[date.month - 1]} ${date.year}';
}

/// Square initials badge in the OTP boxes' style
/// (`border border-ink/15 font-serif`).
class _Monogram extends StatelessWidget {
  const _Monogram({required this.name});

  final String name;

  String get _initials {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '';
    final first = words.first.characters.first;
    final last = words.length > 1 ? words.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 64,
        height: 64,
        alignment: Alignment.center,
        decoration: BoxDecoration(border: Border.all(color: AppColors.ink15)),
        child: Text(
          _initials,
          style: AppText.display(fontSize: 24),
          semanticsLabel: name,
        ),
      ),
    );
  }
}

/// Label / value row with a hairline above it.
class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.ink10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label),
          const SizedBox(height: 6),
          Text(value, style: AppText.input),
        ],
      ),
    );
  }
}
