import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:og_bandits47/core/network/api_client.dart';
import 'package:og_bandits47/features/auth/data/api_auth_service.dart';
import 'package:og_bandits47/features/auth/data/auth_models.dart';
import 'package:og_bandits47/features/auth/data/token_store.dart';

const _user = {
  'id': 7,
  'name': 'Jordan Rivera',
  'email': 'jordan@example.com',
  'role': 'customer',
  'gender': 'female',
  'createdAt': '2026-01-15T10:00:00.000Z',
};

const _session = {
  'token': 'tok-123',
  'expiresAt': '2026-11-28T10:00:00.000Z',
  'user': _user,
};

http.Response _json(int status, Object body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  late List<http.Request> requests;
  late MemoryTokenStore tokens;

  ApiAuthService build(
    Future<http.Response> Function(http.Request request) handler, {
    String? savedToken,
  }) {
    requests = [];
    tokens = MemoryTokenStore(savedToken);
    return ApiAuthService(
      client: ApiClient(
        baseUrl: 'https://api.test/api',
        httpClient: MockClient((request) {
          requests.add(request);
          return handler(request);
        }),
      ),
      tokenStore: tokens,
    );
  }

  Map<String, dynamic> body(http.Request request) =>
      jsonDecode(request.body) as Map<String, dynamic>;

  group('signIn', () {
    test('posts credentials and keeps the session with remember me', () async {
      final auth = build((_) async => _json(200, _session));

      final result = await auth.signIn(
        email: 'jordan@example.com',
        password: 'secret123',
        rememberMe: true,
      );

      expect(result.ok, isTrue);
      expect(requests.single.method, 'POST');
      expect(requests.single.url.toString(), 'https://api.test/api/auth/login');
      expect(body(requests.single), {
        'email': 'jordan@example.com',
        'password': 'secret123',
      });
      expect(tokens.token, 'tok-123');
      expect(auth.currentUser?.name, 'Jordan Rivera');
      expect(auth.currentUser?.shoppingFor, ShoppingFor.female);
    });

    test('without remember me the token is used but not saved', () async {
      final auth = build(
        (r) async => r.url.path.endsWith('/logout')
            ? http.Response('', 204)
            : _json(200, _session),
        savedToken: 'old-token',
      );

      await auth.signIn(email: 'jordan@example.com', password: 'secret123');
      expect(tokens.token, isNull);

      await auth.signOut();
      expect(requests.last.headers['Authorization'], 'Bearer tok-123');
    });

    test('shows the API message for wrong credentials', () async {
      final auth = build(
        (_) async => _json(401, {'error': 'Incorrect email or password.'}),
      );

      final result = await auth.signIn(email: 'a@b.co', password: 'nope');

      expect(result.ok, isFalse);
      expect(result.error, 'Incorrect email or password.');
      expect(result.fieldErrors, isEmpty);
      expect(auth.currentUser, isNull);
    });

    test('reports an unreachable server', () async {
      final auth = build((_) async => throw http.ClientException('offline'));

      final result = await auth.signIn(email: 'a@b.co', password: 'x');

      expect(result.error, ApiException.offlineMessage);
    });
  });

  group('signUp', () {
    test('sends gender only when chosen and keeps the session', () async {
      final auth = build((_) async => _json(201, _session));

      await auth.signUp(name: 'Jordan', email: 'j@x.co', password: 'pw123456');
      expect(body(requests.last), {
        'name': 'Jordan',
        'email': 'j@x.co',
        'password': 'pw123456',
      });

      await auth.signUp(
        name: 'Jordan',
        email: 'j@x.co',
        password: 'pw123456',
        shoppingFor: ShoppingFor.male,
      );
      expect(body(requests.last)['gender'], 'male');
      expect(requests.last.url.path, '/api/auth/signup');
      expect(tokens.token, 'tok-123');
    });

    test('puts field errors under the field, not the button', () async {
      const message = 'An account with this email already exists.';
      final auth = build(
        (_) async => _json(409, {
          'error': message,
          'fields': {
            'email': [message],
          },
        }),
      );

      final result = await auth.signUp(
        name: 'Jordan',
        email: 'j@x.co',
        password: 'pw123456',
      );

      expect(result.fieldErrors, {'email': message});
      expect(result.error, isNull);
    });
  });

  group('forgot password', () {
    test('request returns the API message as the notice', () async {
      final auth = build(
        (_) async => _json(200, {'message': "We've sent it a 6-digit code."}),
      );

      final result = await auth.requestPasswordReset('j@x.co');

      expect(result.ok, isTrue);
      expect(result.notice, "We've sent it a 6-digit code.");
      expect(requests.single.url.path, '/api/auth/forgot-password');
      expect(body(requests.single), {'email': 'j@x.co'});
    });

    test('a wrong code is a form-level error', () async {
      const message = 'That code is incorrect. 3 attempts left.';
      final auth = build(
        (_) async => _json(400, {
          'error': message,
          'fields': {
            'code': [message],
          },
        }),
      );

      final result = await auth.verifyPasswordResetCode('j@x.co', '123456');

      expect(result.ok, isFalse);
      expect(result.error, message);
      expect(result.fieldErrors, isEmpty);
      expect(body(requests.single), {'email': 'j@x.co', 'code': '123456'});
    });

    test('reset signs in on this device', () async {
      final auth = build((_) async => _json(200, _session));

      final result = await auth.resetPassword(
        email: 'j@x.co',
        code: '123456',
        password: 'newpassword1',
      );

      expect(result.ok, isTrue);
      expect(requests.single.url.path, '/api/auth/reset-password');
      expect(body(requests.single), {
        'email': 'j@x.co',
        'code': '123456',
        'password': 'newpassword1',
      });
      expect(tokens.token, 'tok-123');
      expect(auth.currentUser?.email, 'jordan@example.com');
    });

    test('an expired code on reset is a form-level error', () async {
      const message = 'That code has expired. Please request a new one.';
      final auth = build(
        (_) async => _json(400, {
          'error': message,
          'fields': {
            'code': [message],
          },
        }),
      );

      final result = await auth.resetPassword(
        email: 'j@x.co',
        code: '123456',
        password: 'newpassword1',
      );

      expect(result.error, message);
      expect(result.fieldErrors, isEmpty);
      expect(tokens.token, isNull);
      expect(auth.currentUser, isNull);
    });
  });

  group('session', () {
    test('restore validates the saved token with /auth/me', () async {
      final auth = build(
        (_) async => _json(200, {'user': _user}),
        savedToken: 'saved',
      );

      final user = await auth.restoreSession();

      expect(user?.name, 'Jordan Rivera');
      expect(requests.single.method, 'GET');
      expect(requests.single.url.path, '/api/auth/me');
      expect(requests.single.headers['Authorization'], 'Bearer saved');
    });

    test('restore forgets an expired or revoked token', () async {
      final auth = build(
        (_) async => _json(401, {'error': 'Please sign in to continue.'}),
        savedToken: 'stale',
      );

      expect(await auth.restoreSession(), isNull);
      expect(tokens.token, isNull);
    });

    test('restore keeps the token when offline', () async {
      final auth = build(
        (_) async => throw http.ClientException('offline'),
        savedToken: 'saved',
      );

      expect(await auth.restoreSession(), isNull);
      expect(tokens.token, 'saved');
    });

    test('restore without a saved token makes no request', () async {
      final auth = build((_) async => _json(200, {'user': _user}));

      expect(await auth.restoreSession(), isNull);
      expect(requests, isEmpty);
    });

    test('sign out revokes the session and clears it locally', () async {
      final auth = build(
        (r) async => r.url.path.endsWith('/me')
            ? _json(200, {'user': _user})
            : http.Response('', 204),
        savedToken: 'saved',
      );
      await auth.restoreSession();

      await auth.signOut();

      expect(requests.last.method, 'POST');
      expect(requests.last.url.path, '/api/auth/logout');
      expect(requests.last.headers['Authorization'], 'Bearer saved');
      expect(tokens.token, isNull);
      expect(auth.currentUser, isNull);
    });

    test('sign out still clears the session when offline', () async {
      var online = true;
      final auth = build((_) async {
        if (!online) throw http.ClientException('offline');
        return _json(200, _session);
      });
      await auth.signIn(email: 'a@b.co', password: 'x', rememberMe: true);
      online = false;

      await auth.signOut();

      expect(tokens.token, isNull);
      expect(auth.currentUser, isNull);
    });
  });
}
