// Guards for settings App Review depends on. If one of these fails, the
// release is likely to be rejected — see docs/HANDOVER.md section 5.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifestyle/app/data/api_config.dart';
import 'package:lifestyle/app/data/models.dart';
import 'package:lifestyle/app/utils/content_filter.dart';
import 'package:lifestyle/app/utils/post_share.dart';
import 'package:lifestyle/app/utils/shop_share.dart';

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

    test('shared posts and shops carry both store links', () {
      expect(kAppStoreLink,
          'https://apps.apple.com/in/app/life-style-exposure/id6810941305');
      expect(kPlayStoreLink,
          startsWith('https://play.google.com/store/apps/details?id=com.varia.lifestyle'));
      final post = buildPostShareText(PostModel.fromJson({'id': 1, 'description': 'New arrivals'}));
      final shop = buildShopShareText(ShopModel.fromJson({'id': 1, 'firm_name': 'Demo Salon'}));
      for (final text in [post, shop]) {
        expect(text, contains(kAppStoreLink));
        expect(text, contains(kPlayStoreLink));
      }
    });
  });
}
