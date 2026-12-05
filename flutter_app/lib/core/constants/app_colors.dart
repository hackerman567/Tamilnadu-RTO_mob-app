import 'package:flutter/material.dart';

class AppColors {
  // Primary Gradients
  static const Color emerald = Color(0xFF10B981);
  static const Color teal = Color(0xFF0D9488);
  static const Color deepTeal = Color(0xFF0F766E);
  
  // Backgrounds
  static const Color background = Color(0xFF0A1628);
  static const Color surface = Color(0xFF142036);
  static const Color glassBase = Color(0x1FDEE2E6); // ~12% White
  static const Color glassBorder = Color(0x26FFFFFF); // ~15% White
  
  // Accents & Actions
  static const Color gold = Color(0xFFF59E0B);
  static const Color accent = Color(0xFF2DD4BF);
  
  // Status Colors
  static const Color statusGreen = Color(0xFF10B981);
  static const Color statusAmber = Color(0xFFF59E0B);
  static const Color statusRed = Color(0xFFEF4444);
  static const Color statusBlue = Color(0xFF3B82F6);
  
  // Text Colors
  static const Color textPrimary = Color(0xFFF8FAFB);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Gradient helper
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [emerald, teal, deepTeal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x1AFFFFFF), Color(0x05FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
