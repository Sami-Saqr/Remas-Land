import 'package:flutter/material.dart';

/// Border radius tokens extracted from Figma.
abstract final class AppRadii {
  static const double xs = 4;
  static const double sm = 6;
  static const double compact = 7;
  static const double md = 8;
  static const double card = 10;
  static const double lg = 12;
  static const double button = 14;
  static const double badgePill = 15;
  static const double xl = 16;
  static const double authInput = 18;
  static const double authButton = 24;
  static const double pill = 9999;

  static const BorderRadius radiusXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius radiusCompact = BorderRadius.all(
    Radius.circular(compact),
  );
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius radiusCard = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius radiusButton = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius radiusBadgePill = BorderRadius.all(
    Radius.circular(badgePill),
  );
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius radiusAuthInput = BorderRadius.all(
    Radius.circular(authInput),
  );
  static const BorderRadius radiusAuthButton = BorderRadius.all(
    Radius.circular(authButton),
  );
  static const BorderRadius radiusPill = BorderRadius.all(
    Radius.circular(pill),
  );
}
