// lib/models/wire_color_settings.dart

import 'package:flutter/material.dart';

/// Wire color configuration for wiring diagrams.
///
/// Stores user-configurable colors for phase wires (U, V, W) and coil wires.
/// Follows IEC 60446 standards by default but allows customization.
class WireColorSettings {
  /// U phase wire color (default: Black per IEC 60446 L2)
  final Color uPhaseColor;

  /// V phase wire color (default: Brown per IEC 60446 L1)
  final Color vPhaseColor;

  /// W phase wire color (default: Grey per IEC 60446 L3)
  final Color wPhaseColor;

  /// Coil positive wire color (default: Red)
  final Color coilPlusColor;

  /// Coil negative wire color (default: Blue)
  final Color coilMinusColor;

  /// Horizontal spacing for coil wires when moving vertically
  final double coilWireSpacing;

  /// Whether to show wire gauge labels (e.g. "3x 2.5mm²") on power wires
  final bool showWireGaugeLabels;

  const WireColorSettings({
    this.uPhaseColor = const Color(0xFF424242), // Black (IEC L2)
    this.vPhaseColor = const Color(0xFF8D6E63), // Brown (IEC L1)
    this.wPhaseColor = const Color(0xFF757575), // Grey (IEC L3)
    this.coilPlusColor = const Color(0xFFD32F2F), // Red
    this.coilMinusColor = const Color(0xFF1976D2), // Blue
    this.coilWireSpacing = 10.0, // Default 10px spacing
    this.showWireGaugeLabels = true,
  });

  /// Create settings from JSON.
  factory WireColorSettings.fromJson(Map<String, dynamic> json) {
    return WireColorSettings(
      uPhaseColor: Color(json['uPhaseColor'] as int? ?? 0xFF424242),
      vPhaseColor: Color(json['vPhaseColor'] as int? ?? 0xFF8D6E63),
      wPhaseColor: Color(json['wPhaseColor'] as int? ?? 0xFF757575),
      coilPlusColor: Color(json['coilPlusColor'] as int? ?? 0xFFD32F2F),
      coilMinusColor:
          Color(json['coilMinusColor'] as int? ?? 0xFF1976D2),
      coilWireSpacing:
          (json['coilWireSpacing'] as num?)?.toDouble() ?? 10.0,
      showWireGaugeLabels: json['showWireGaugeLabels'] as bool? ?? true,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'uPhaseColor': uPhaseColor.toARGB32(),
      'vPhaseColor': vPhaseColor.toARGB32(),
      'wPhaseColor': wPhaseColor.toARGB32(),
      'coilPlusColor': coilPlusColor.toARGB32(),
      'coilMinusColor': coilMinusColor.toARGB32(),
      'coilWireSpacing': coilWireSpacing,
      'showWireGaugeLabels': showWireGaugeLabels,
    };
  }

  /// Create a copy with optional field overrides
  WireColorSettings copyWith({
    Color? uPhaseColor,
    Color? vPhaseColor,
    Color? wPhaseColor,
    Color? coilPlusColor,
    Color? coilMinusColor,
    double? coilWireSpacing,
    bool? showWireGaugeLabels,
  }) {
    return WireColorSettings(
      uPhaseColor: uPhaseColor ?? this.uPhaseColor,
      vPhaseColor: vPhaseColor ?? this.vPhaseColor,
      wPhaseColor: wPhaseColor ?? this.wPhaseColor,
      coilPlusColor: coilPlusColor ?? this.coilPlusColor,
      coilMinusColor: coilMinusColor ?? this.coilMinusColor,
      coilWireSpacing: coilWireSpacing ?? this.coilWireSpacing,
      showWireGaugeLabels: showWireGaugeLabels ?? this.showWireGaugeLabels,
    );
  }

  /// Get color for a specific phase terminal
  Color getPhaseColor(String terminalLabel) {
    if (terminalLabel.contains('U')) return uPhaseColor;
    if (terminalLabel.contains('V')) return vPhaseColor;
    if (terminalLabel.contains('W')) return wPhaseColor;
    return Colors.black; // Fallback
  }

  /// Get color for coil wire based on polarity
  Color getCoilColor(bool isPositive) {
    return isPositive ? coilPlusColor : coilMinusColor;
  }

  /// Default IEC 60446 colors (for reset functionality)
  static const WireColorSettings iecDefault = WireColorSettings();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WireColorSettings &&
          runtimeType == other.runtimeType &&
          uPhaseColor == other.uPhaseColor &&
          vPhaseColor == other.vPhaseColor &&
          wPhaseColor == other.wPhaseColor &&
          coilPlusColor == other.coilPlusColor &&
          coilMinusColor == other.coilMinusColor &&
          coilWireSpacing == other.coilWireSpacing &&
          showWireGaugeLabels == other.showWireGaugeLabels;

  @override
  int get hashCode => Object.hash(
        uPhaseColor,
        vPhaseColor,
        wPhaseColor,
        coilPlusColor,
        coilMinusColor,
        coilWireSpacing,
        showWireGaugeLabels,
      );
}
