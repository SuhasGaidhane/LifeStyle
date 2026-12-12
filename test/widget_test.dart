// Guards for settings App Review depends on. If one of these fails, the
// release is likely to be rejected — see docs/HANDOVER.md section 5.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifestyle/app/data/api_config.dart';
import 'package:lifestyle/app/utils/content_filter.dart';

void main() {
  group('App Review compliance', () {
    test('demo login cannot belong to a real Indian mobile number', () {
      expect(ApiConfig.reviewMobile, hasLength(10));
      expect(RegExp(r'^[6-9]').hasMatch(ApiConfig.reviewMobile), isFalse);
      expect(ApiConfig.reviewOtp, hasLength(6));
    });

    test('server and legal pages use HTTPS (App Transport Security)', () {
      for (final url in [
        ApiConfig.baseUrl,
        ApiConfig.rootUrl,
        ApiConfig.privacyUrl,
        ApiConfig.termsUrl,
      ]) {
        expect(Uri.parse(url).scheme, 'https', reason: url);
      }
    });

    test('App Store id is set for iOS share and update links', () {
      expect(ApiConfig.iosAppStoreId, matches(RegExp(r'^\d+$')));
    });

    test('Info.plist has a purpose string for every sensitive permission', () {
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      for (final key in [
        'NSCameraUsageDescription',
        'NSPhotoLibraryUsageDescription',
        'NSPhotoLibraryAddUsageDescription',
        'NSMicrophoneUsageDescription',
        'NSLocationWhenInUseUsageDescription',
        'NSLocationAlwaysAndWhenInUseUsageDescription',
      ]) {
        expect(plist, contains('<key>$key</key>'), reason: key);
      }
      expect(plist, contains('<key>ITSAppUsesNonExemptEncryption</key>'));
      expect(plist, isNot(contains('NSAllowsArbitraryLoads')));
    });

    test('UIScene lifecycle is adopted (iOS 27 stops apps without it)', () {
      final plist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(plist, contains('<key>UIApplicationSceneManifest</key>'));
      expect(plist, contains('<string>FlutterSceneDelegate</string>'));
      final delegate = File('ios/Runner/AppDelegate.swift').readAsStringSync();
      expect(delegate, contains('FlutterImplicitEngineDelegate'));
      expect(delegate, contains('engineBridge.pluginRegistry'));
    });

    test('objectionable words are filtered from posts and comments (1.2)', () {
      for (final bad in ['what the FUCK', 'sh1t post', 'fuuuck', 'tu chutiya hai', 'B@stard', 'रंडी']) {
        expect(ContentFilter.isObjectionable(bad), isTrue, reason: bad);
      }
      for (final ok in ['Best salon in Scunthorpe', 'Classic interiors', 'Nude lipstick shades',
          'Unisex salon', 'New shop opening in Pune!', 'Assam tea', 'Pet shop for kutta lovers']) {
        expect(ContentFilter.isObjectionable(ok), isFalse, reason: ok);
      }
    });

    test('iOS share links do not point to Google Play', () {
      final share = File('lib/app/utils/post_share.dart').readAsStringSync();
      expect(share, contains('apps.apple.com'));
    });
  });
}
