import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:og_bandits47/app/app.dart';
import 'package:og_bandits47/features/auth/data/auth_models.dart';
import 'package:og_bandits47/features/auth/data/auth_service.dart';
import 'package:og_bandits47/features/splash/splash_screen.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester, {AuthUser? signedInAs}) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      OgBanditsApp(
        authService: MockAuthService(
          latency: const Duration(milliseconds: 10),
          signedInAs: signedInAs,
        ),
      ),
    );
  }

  Future<void> pumpFor(
    WidgetTester tester, [
    Duration total = const Duration(milliseconds: 800),
  ]) async {
    const step = Duration(milliseconds: 50);
    for (var t = Duration.zero; t < total; t += step) {
      await tester.pump(step);
    }
  }

  Future<void> passSplash(WidgetTester tester) async {
    expect(find.text('OG BANDITS 47'), findsOneWidget);
    expect(find.text('BUY LUXURY. WEAR LUXURY.'), findsOneWidget);
    expect(find.text('PRESENTED BY'), findsOneWidget);
    expect(find.text('Harjot Pandheer'), findsOneWidget);
    await tester.pump(SplashScreen.duration);
    await tester.pumpAndSettle();
  }

  testWidgets('splash leads to sign in', (tester) async {
    await pumpApp(tester);
    await passSplash(tester);

    expect(find.text('WELCOME BACK'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('SIGN IN'), findsOneWidget); // button
    expect(find.text('Forgot password?'), findsOneWidget);
  });

  testWidgets('sign in validates empty fields', (tester) async {
    await pumpApp(tester);
    await passSplash(tester);

    await tester.tap(find.text('SIGN IN'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
  });

  testWidgets('sign in -> my profile -> sign out', (tester) async {
    await pumpApp(tester);
    await passSplash(tester);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'jordan@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.text('SIGN IN'));
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Jordan Rivera'), findsOneWidget);
    expect(find.text('jordan@example.com'), findsOneWidget);
    expect(find.text('Not specified'), findsOneWidget);
    expect(find.text('January 2026'), findsOneWidget);
    expect(find.text('JR'), findsOneWidget);

    await tester.ensureVisible(find.text('SIGN OUT'));
    await tester.tap(find.text('SIGN OUT'));
    await tester.pumpAndSettle();

    expect(find.text('WELCOME BACK'), findsOneWidget);
    expect(find.text('My Profile'), findsNothing);
  });

  testWidgets('a saved session skips sign in', (tester) async {
    await pumpApp(
      tester,
      signedInAs: const AuthUser(
        id: 1,
        name: 'Ava',
        email: 'ava@example.com',
        gender: 'female',
      ),
    );
    await passSplash(tester);

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('ava@example.com'), findsOneWidget);
    expect(find.text("Women's Fashion"), findsOneWidget);
    expect(find.text('MEMBER SINCE'), findsNothing); // no createdAt
  });

  testWidgets('create account -> my profile', (tester) async {
    await pumpApp(tester);
    await passSplash(tester);

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Sam Lee');
    await tester.enterText(fields.at(1), 'sam@example.com');
    await tester.enterText(fields.at(2), 'password1');
    const terms = 'I agree to the Terms of Service and Privacy Policy.';
    await tester.ensureVisible(find.text(terms));
    await tester.tap(find.text(terms));
    await tester.ensureVisible(find.text('CREATE ACCOUNT'));
    await tester.tap(find.text('CREATE ACCOUNT'));
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Sam Lee'), findsOneWidget);
    expect(find.text('SL'), findsOneWidget);
  });

  testWidgets('sign in -> create account -> back', (tester) async {
    await pumpApp(tester);
    await passSplash(tester);

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text("Prefer not to say"), findsOneWidget);

    await tester.ensureVisible(find.text('CREATE ACCOUNT'));
    await tester.tap(find.text('CREATE ACCOUNT'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(
      find.text('Please agree to the Terms of Service and Privacy Policy.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('WELCOME BACK'), findsOneWidget);
  });

  testWidgets('forgot password full flow signs in', (tester) async {
    await pumpApp(tester);
    await passSplash(tester);

    await tester.enterText(find.byType(TextField).first, 'you@example.com');
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot Password'), findsOneWidget);
    expect(find.text('1. EMAIL'), findsOneWidget);

    // Step 1 – email (pre-filled from sign in).
    await tester.tap(find.text('SEND OTP'));
    // The OTP caret blinks indefinitely, so pump for a fixed time instead of
    // pumpAndSettle while the verify step is on screen.
    await pumpFor(tester);
    expect(find.text('ENTER CODE'), findsOneWidget);
    expect(find.textContaining('Resend in'), findsOneWidget);

    // Step 2 – OTP.
    await tester.enterText(find.byType(TextField).last, '123456');
    await pumpFor(tester, const Duration(milliseconds: 200));
    await tester.tap(find.text('VERIFY OTP'));
    await pumpFor(tester);
    await tester.pumpAndSettle();

    // Step 3 – new password with a mismatch first.
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'newpassword1');
    await tester.enterText(fields.at(1), 'different');
    await tester.tap(find.text('RESET PASSWORD'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(fields.at(1), 'newpassword1');
    await tester.tap(find.text('RESET PASSWORD'));
    await tester.pumpAndSettle();

    // Done: the reset signed the customer in.
    expect(find.text('Password Reset'), findsOneWidget);
    await tester.tap(find.text('CONTINUE'));
    await tester.pumpAndSettle();

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('you@example.com'), findsOneWidget);
  });
}
