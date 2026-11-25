import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Platform helpers for iOS 26 native Liquid Glass integration.
///
/// On iOS (IPA builds), native Liquid Glass is unconditionally active with no
/// legacy UI fallback toggle.
class GlassPlatform {
  const GlassPlatform._();

  static const MethodChannel _capabilityChannel = MethodChannel('slive/ios_liquid_glass');

  static bool get isIOS => !kIsWeb && Platform.isIOS;

  static bool get useNativeGlass => isIOS;

  /// Optional capability probe for diagnostics/logging on iOS.
  static Future<Map<String, dynamic>> queryCapabilities() async {
    if (!isIOS) {
      return const <String, dynamic>{'supportsLiquidGlass': false};
    }
    try {
      final result = await _capabilityChannel.invokeMapMethod<String, dynamic>('getCapabilities');
      return result ?? const <String, dynamic>{'supportsLiquidGlass': false};
    } on PlatformException {
      return const <String, dynamic>{'supportsLiquidGlass': false};
    } on MissingPluginException {
      return const <String, dynamic>{'supportsLiquidGlass': false};
    }
  }
}

/// Maps directly to iOS 26 `UIGlassEffect.Style`.
enum GlassStyle {
  regular,
  clear,
}

/// Maps directly to iOS 26 `UIButton.Configuration` glass factory variants.
enum GlassButtonVariant {
  regular,
  prominent,
  clear,
  prominentClear,
}

/// Internal helpers for serializing Dart UI values across the iOS PlatformView channel.
class GlassChannelCodec {
  const GlassChannelCodec._();

  static int? colorToArgb(Color? color) => color?.toARGB32();

  static String styleName(GlassStyle style) {
    switch (style) {
      case GlassStyle.regular:
        return 'regular';
      case GlassStyle.clear:
        return 'clear';
    }
  }

  static String buttonVariantName(GlassButtonVariant variant) {
    switch (variant) {
      case GlassButtonVariant.regular:
        return 'regular';
      case GlassButtonVariant.prominent:
        return 'prominent';
      case GlassButtonVariant.clear:
        return 'clear';
      case GlassButtonVariant.prominentClear:
        return 'prominentClear';
    }
  }

  static Future<void> invokeSafe(
    MethodChannel? channel,
    String method, [
    Object? arguments,
  ]) async {
    if (channel == null) return;
    try {
      await channel.invokeMethod<void>(method, arguments);
    } on PlatformException {
      // View may have been torn down mid-frame on route pop.
    } on MissingPluginException {
      // Safe in widget tests or non-iOS hosts.
    }
  }
}
