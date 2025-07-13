import 'dart:async';
// ignore: deprecated_member_use
import 'dart:html' as html;
// ignore: deprecated_member_use
import 'dart:js' as js;
// ignore: deprecated_member_use
import 'dart:js_util';

import 'package:firebase_auth/firebase_auth.dart';
// ignore: deprecated_member_use
import 'package:js/js.dart';

import 'google_sign_in_platform.dart';

class GoogleSignInPlatformImpl extends GoogleSignInPlatform {
  @override
  Future<User?> signInWithGoogle() async {
    final completer = Completer<User?>();

    // Get client ID from meta tag
    // ignore: deprecated_member_use
    final meta = html.document.querySelector('meta[name="google-signin-client_id"]');
    final clientId = meta?.getAttribute('content');
    if (clientId == null || clientId.isEmpty) {
      completer.completeError('Google Client ID not found in meta tag.');
      return completer.future;
    }

    // Load the Google Identity Services script if not already loaded
    // ignore: deprecated_member_use
    if (js.context['google'] == null || js.context['google']['accounts'] == null) {
      final script = html.ScriptElement()
        ..src = 'https://accounts.google.com/gsi/client'
        ..async = true
        ..defer = true;
      html.document.head!.append(script);
      await script.onLoad.first;
    }

    // Register the callback using allowInterop
    // ignore: deprecated_member_use
    js.context['onGoogleSignIn'] = allowInterop((response) async {
      final idToken = response['credential'];
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      completer.complete(userCredential.user);
    });

    // Initialize and prompt
    // ignore: deprecated_member_use
    js.context.callMethod('eval', [
      '''
      window.google.accounts.id.initialize({
        client_id: "$clientId",
        callback: onGoogleSignIn
      });
      window.google.accounts.id.prompt();
      '''
    ]);

    return completer.future;
  }
}
