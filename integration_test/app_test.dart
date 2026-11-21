// End-to-end walkthrough of the auth flows on a real device / simulator.
//
// Run:
//   flutter drive -d <device> \
//     --driver=test_driver/integration_test.dart \
//     --target=integration_test/app_test.dart
//
// Screenshots are written to build/screenshots/ (or $SHOT_DIR).
//
// Uses MockAuthService (any credentials / code succeed), so it needs no
// backend and creates no accounts.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:og_bandits47/app/app.dart';
import 'package:og_bandits47/features/auth/data/auth_service.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Pumps real frames for [duration] (pumpAndSettle can't be used while the
  /// OTP caret is blinking).
  Future<void> pumpFor(
    WidgetTester tester, [
    Duration duration = const Duration(milliseconds: 600),
  ]) async {
    final end = DateTime.now().add(duration);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Waits until [finder] matches, failing after [timeout].
  Future<void> waitFor(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final end = DateTime.now().add(timeout);
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        fail('Timed out waiting for $finder');
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(String name) => binding.takeScreenshot(name);

  /// Success snackbars float over the bottom of the screen for 4s; clear
  /// them so they can't swallow the next tap.
  void dismissSnackBar(WidgetTester tester) {
    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .removeCurrentSnackBar();
  }

  /// Scrolls [finder] into view (as a user would when the keyboard covers
  /// part of the form) and taps it, without waiting afterwards.
  Future<void> tapNow(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await pumpFor(tester, const Duration(milliseconds: 300));
    await tester.tap(finder);
  }

  /// Taps a field before typing, like a user. (flutter_test's enterText
  /// alone won't reconnect the keyboard to a field it typed into earlier
  /// once that field has lost focus, and the text would be dropped.)
  Future<void> typeInto(WidgetTester tester, Finder field, String text) async {
    await tapNow(tester, field);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(field, text);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tapNow(tester, find.text(text));
    await pumpFor(tester);
  }

  TextField fieldWithHint(WidgetTester tester, String hint, {int index = 0}) {
    final fields = tester.widgetList<TextField>(find.byType(TextField));
    return fields.where((f) => f.decoration?.hintText == hint).elementAt(index);
  }

  Finder fieldFinder(String hint, {int index = 0}) => find
      .byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == hint,
      )
      .at(index);

  /// Signs out from My Profile and waits for the sign-in screen.
  Future<void> signOut(WidgetTester tester) async {
    await tapNow(tester, find.text('SIGN OUT'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('SIGNING OUT…'), findsOneWidget);
    await waitFor(tester, find.text('WELCOME BACK'));
    await pumpFor(tester, const Duration(milliseconds: 900));
    dismissSnackBar(tester);
  }

  testWidgets('splash → login → profile → register → forgot password', (
    tester,
  ) async {
    // A tap that would miss its target (e.g. hidden behind the keyboard)
    // fails the test instead of only logging a warning.
    WidgetController.hitTestWarningShouldBeFatal = true;
    final semantics = tester.ensureSemantics();
    runApp(OgBanditsApp(authService: MockAuthService()));
    await tester.pump();

    // ── Splash ────────────────────────────────────────────────────────────
    await waitFor(tester, find.text('OG BANDITS 47'));
    expect(find.text('BUY LUXURY. WEAR LUXURY.'), findsOneWidget);
    await pumpFor(tester, const Duration(milliseconds: 1500));
    // Checked once the fade-in is done: content at opacity 0 is (correctly)
    // hidden from screen readers.
    expect(find.bySemanticsLabel('OG BANDITS 47'), findsWidgets);
    await shot('01_splash');

    // ── Login ─────────────────────────────────────────────────────────────
    await waitFor(tester, find.text('WELCOME BACK'));
    await pumpFor(tester, const Duration(milliseconds: 900));
    expect(find.text('Sign In'), findsOneWidget);
    expect(
      find.text('Access your orders, wishlist, and saved details.'),
      findsOneWidget,
    );
    await shot('02_login');

    // Empty submit → both field errors.
    await tapText(tester, 'SIGN IN');
    expect(find.text('Please enter your email.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
    await shot('03_login_empty_errors');

    // Invalid email; typing clears the password error.
    await typeInto(tester, fieldFinder('you@example.com'), 'not-an-email');
    await typeInto(tester, fieldFinder('••••••••'), 'secret123');
    await pumpFor(tester);
    expect(find.text('Please enter your password.'), findsNothing);
    await tapText(tester, 'SIGN IN');
    expect(find.text('Please enter a valid email address.'), findsOneWidget);

    // Show / hide password.
    expect(fieldWithHint(tester, '••••••••').obscureText, isTrue);
    await tapNow(tester, find.bySemanticsLabel('Show password'));
    await pumpFor(tester);
    expect(fieldWithHint(tester, '••••••••').obscureText, isFalse);
    await tapNow(tester, find.bySemanticsLabel('Hide password'));
    await pumpFor(tester);
    expect(fieldWithHint(tester, '••••••••').obscureText, isTrue);

    // Remember me toggles.
    await tapText(tester, 'Remember me');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Remember me')),
      isSemantics(isChecked: true),
    );

    // Valid sign in → loading label → success snackbar → My Profile.
    await typeInto(
      tester,
      fieldFinder('you@example.com'),
      'jordan@example.com',
    );
    await pumpFor(tester, const Duration(milliseconds: 200));
    await tapNow(tester, find.text('SIGN IN'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('SIGNING IN…'), findsOneWidget);
    await waitFor(tester, find.text('Welcome back — you are signed in.'));
    await waitFor(tester, find.text('My Profile'));
    await pumpFor(tester, const Duration(milliseconds: 900));
    expect(find.text('jordan@example.com'), findsOneWidget);
    expect(find.text('Not specified'), findsOneWidget);
    await shot('04_profile');
    dismissSnackBar(tester);

    // ── Sign out ──────────────────────────────────────────────────────────
    await signOut(tester);

    // ── Register ──────────────────────────────────────────────────────────
    await tapText(tester, 'Create an account');
    await waitFor(tester, find.text('JOIN US'));
    await pumpFor(tester, const Duration(milliseconds: 900));
    expect(find.text('Create Account'), findsOneWidget);
    expect(
      find.text('Helps us send you relevant new-arrival emails.'),
      findsOneWidget,
    );
    await shot('05_register');

    await tapText(tester, 'CREATE ACCOUNT');
    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter your email.'), findsOneWidget);
    expect(find.text('Please enter a password.'), findsOneWidget);
    expect(
      find.text('Please agree to the Terms of Service and Privacy Policy.'),
      findsOneWidget,
    );
    await shot('06_register_errors');

    await typeInto(tester, fieldFinder('Jordan Rivera'), 'Jordan Rivera');
    await typeInto(
      tester,
      fieldFinder('you@example.com'),
      'jordan@example.com',
    );
    await typeInto(tester, fieldFinder('••••••••'), 'short');
    await pumpFor(tester);
    await tapText(tester, 'CREATE ACCOUNT');
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );

    await typeInto(tester, fieldFinder('••••••••'), 'longenough1');
    // Shopping For dropdown.
    await tapText(tester, 'Prefer not to say');
    await pumpFor(tester);
    await tapNow(tester, find.text("Women's Fashion").last);
    await pumpFor(tester);
    expect(find.text("Women's Fashion"), findsOneWidget);
    // Terms.
    await tapText(
      tester,
      'I agree to the Terms of Service and Privacy Policy.',
    );
    expect(
      find.text('Please agree to the Terms of Service and Privacy Policy.'),
      findsNothing,
    );
    await tapNow(tester, find.text('CREATE ACCOUNT'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('CREATING ACCOUNT…'), findsOneWidget);
    await waitFor(
      tester,
      find.text('Account created. Welcome to OG BANDITS 47.'),
    );
    await waitFor(tester, find.text('My Profile'));
    await pumpFor(tester, const Duration(milliseconds: 900));
    expect(find.text("Women's Fashion"), findsOneWidget);
    await shot('07_profile_after_signup');
    dismissSnackBar(tester);

    // Back to sign in, with the email typed for the forgot-password step.
    await signOut(tester);
    await typeInto(
      tester,
      fieldFinder('you@example.com'),
      'jordan@example.com',
    );
    await pumpFor(tester);

    // ── Forgot password: close button ─────────────────────────────────────
    await tapText(tester, 'Forgot password?');
    await waitFor(tester, find.text('Forgot Password'));
    await pumpFor(tester, const Duration(milliseconds: 900));
    await tapNow(tester, find.bySemanticsLabel('Close'));
    await pumpFor(tester, const Duration(milliseconds: 900));
    expect(find.text('Forgot Password'), findsNothing);
    expect(find.text('WELCOME BACK'), findsOneWidget);

    // ── Forgot password: full flow ────────────────────────────────────────
    await tapText(tester, 'Forgot password?');
    await waitFor(tester, find.text('ACCOUNT RECOVERY'));
    await pumpFor(tester, const Duration(milliseconds: 900));
    // Email carried over from the sign-in form.
    expect(
      fieldWithHint(tester, 'you@example.com').controller?.text,
      'jordan@example.com',
    );
    expect(find.text('1. EMAIL'), findsOneWidget);
    await shot('08_forgot_email');

    // Empty email → error.
    await typeInto(tester, fieldFinder('you@example.com'), '');
    await tapText(tester, 'SEND OTP');
    expect(find.text('Please enter your email.'), findsOneWidget);

    await typeInto(
      tester,
      fieldFinder('you@example.com'),
      'jordan@example.com',
    );
    await tapNow(tester, find.text('SEND OTP'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('SENDING CODE…'), findsOneWidget);
    await waitFor(tester, find.text('ENTER CODE'));
    await pumpFor(tester);
    expect(find.text('jordan@example.com'), findsOneWidget);
    expect(find.textContaining('Resend in'), findsOneWidget);

    // Partial code → Verify disabled (tap does nothing).
    final otpField = find.byType(TextField).last;
    await tester.enterText(otpField, '4829');
    await pumpFor(tester);
    await tapNow(tester, find.text('VERIFY OTP'));
    await pumpFor(tester, const Duration(milliseconds: 1200));
    expect(find.text('ENTER CODE'), findsOneWidget);
    await shot('09_forgot_verify_partial');

    // "Change" goes back to the email step and keeps the email.
    await tapText(tester, 'Change');
    await pumpFor(tester);
    expect(find.text('SEND OTP'), findsOneWidget);
    await tapNow(tester, find.text('SEND OTP'));
    await waitFor(tester, find.text('ENTER CODE'));
    await pumpFor(tester);

    // Non-digits are filtered; full code enables Verify.
    await tester.enterText(find.byType(TextField).last, '48a29b13');
    await pumpFor(tester);
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller?.text,
      '482913',
    );
    await shot('10_forgot_verify_full');
    await tapNow(tester, find.text('VERIFY OTP'));
    await waitFor(tester, find.text('NEW PASSWORD'));
    await pumpFor(tester);
    expect(
      find.text('Code verified. Choose a new password for jordan@example.com.'),
      findsOneWidget,
    );

    // Too short + mismatch.
    await typeInto(tester, fieldFinder('••••••••', index: 0), 'short');
    await typeInto(tester, fieldFinder('••••••••', index: 1), 'other');
    await tapText(tester, 'RESET PASSWORD');
    expect(
      find.text('Password must be at least 8 characters.'),
      findsOneWidget,
    );
    expect(find.text('Passwords do not match.'), findsOneWidget);
    await shot('11_forgot_password_errors');

    await typeInto(tester, fieldFinder('••••••••', index: 0), 'brandnew123');
    await typeInto(tester, fieldFinder('••••••••', index: 1), 'brandnew123');
    await tapNow(tester, find.text('RESET PASSWORD'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('SAVING…'), findsOneWidget);
    await waitFor(tester, find.text('Password Reset'));
    await pumpFor(tester);
    await shot('12_forgot_done');

    // Done → the reset signed the customer in → My Profile.
    await tapText(tester, 'CONTINUE');
    await waitFor(tester, find.text('My Profile'));
    await pumpFor(tester, const Duration(milliseconds: 900));
    expect(find.text('jordan@example.com'), findsOneWidget);
    await shot('13_profile_after_reset');
    semantics.dispose();
  });
}
