import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// App Store rules (Guideline 3.1.1 / 3.1.3) differ from Google Play's:
/// on iOS the app must not sell listings with its own payment system, show
/// their prices, or lock features behind a purchase made outside the app.
///
/// So on iOS:
///  • premium services are open to everyone (the server doesn't gate the
///    shop lists; only the app did);
///  • Add Shop sends a free listing request to the admin panel instead of
///    opening Razorpay, and shows no prices;
///  • nothing mentions paying, unlocking or premium access.
/// Android keeps the paid Razorpay flow.
bool get isAppStoreBuild => !kIsWeb && Platform.isIOS;
