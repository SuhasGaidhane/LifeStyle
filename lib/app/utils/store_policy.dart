import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

/// App Store rules (Guideline 3.1.1 / 3.1.3) differ from Google Play's:
/// on iOS the app must not sell listings with its own payment system, show
/// their prices, or lock features behind a purchase made outside the app.
///
/// So on iOS:
///  • premium services are open to everyone (the server doesn't gate the
///    shop lists; only the app did);
///  • nothing mentions unlocking or premium access.
bool get isAppStoreBuild => !kIsWeb && Platform.isIOS;

/// Add Shop payment on iPhone.
///   true  → same as Android: prices, "Continue to Payment", live Razorpay.
///   false → no prices; "Send Listing Request" sends the details to the admin
///           panel (contact messages) and the team sets the shop up.
/// Switched back to true on 22 Dec 2026 at the owner's request. Apple may
/// reject the app under Guideline 3.1.1 for this; set false to undo.
const bool kIosShopPayments = true;

/// True when Add Shop sends a free listing request instead of taking payment.
bool get shopListingByRequest => isAppStoreBuild && !kIosShopPayments;
