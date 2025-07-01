import 'google_sign_in_mobile.dart' if (dart.library.html) 'google_sign_in_web.dart' as impl;

export 'google_sign_in_platform.dart';

typedef GoogleSignInPlatformImpl = impl.GoogleSignInPlatformImpl;

GoogleSignInPlatformImpl getGoogleSignInPlatform() => impl.GoogleSignInPlatformImpl();
