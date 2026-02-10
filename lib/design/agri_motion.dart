import 'package:flutter/material.dart';

class AgriMotion {
  static const Duration micro = Duration(milliseconds: 200);
  static const Duration slider = Duration(milliseconds: 300);
  static const Duration fade = Duration(milliseconds: 500);
  static const Duration stagger = Duration(milliseconds: 200);
  static const Duration bars = Duration(milliseconds: 500);
  static const Duration pulse = Duration(seconds: 2);

  static const Curve ease = Curves.easeInOut;
  static const Curve easeOut = Curves.easeOutCubic;

  static bool reduced(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    if (media == null) return false;
    return media.disableAnimations;
  }

  static Duration maybe(Duration d, {required bool reduced}) => reduced ? Duration.zero : d;
}
