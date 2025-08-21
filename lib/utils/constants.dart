// lib/utils/constants.dart
import 'package:flutter/material.dart';

class AppConstants {
  // Información de la aplicación
  static const String appName = 'Oftalmología Flutter';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Generador de Páginas Web Oftalmológicas';

  // Colores por defecto
  static const Color primaryColor = Color(0xFF667eea);
  static const Color secondaryColor = Color(0xFF764ba2);
  static const Color accentColor = Color(0xFF3b82f6);
  static const Color textColor = Color(0xFF1f2937);
  static const Color backgroundColor = Color(0xFFffffff);
  static const Color errorColor = Color(0xFFdc2626);
  static const Color successColor = Color(0xFF059669);
  static const Color warningColor = Color(0xFFd97706);

  // Gradientes
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryColor, secondaryColor],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [Color(0xFF4facfe), Color(0xFF00f2fe)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Tamaños de fuente
  static const double fontSizeSmall = 12.0;
  static const double fontSizeMedium = 16.0;
  static const double fontSizeLarge = 20.0;
  static const double fontSizeXLarge = 24.0;

  // Espaciado
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;

  // Bordes
  static const double borderRadius = 12.0;
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusLarge = 16.0;

  // Validaciones
  static const int maxNombreLength = 100;
  static const int maxDescripcionLength = 500;
  static const int maxTelefonoLength = 20;
  static const int maxEmailLength = 100;
}

class ValidationUtils {
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName es requerido';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email es requerido';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Ingresa un email válido';
    }
    
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Teléfono es requerido';
    }
    
    final phoneRegex = RegExp(r'^[\+]?[0-9\s\-\(\)]{8,}$');
    if (!phoneRegex.hasMatch(value.trim())) {
      return 'Ingresa un teléfono válido';
    }
    
    return null;
  }

  static String? validateLength(String? value, String fieldName, int maxLength) {
    if (value != null && value.length > maxLength) {
      return '$fieldName no puede tener más de $maxLength caracteres';
    }
    return null;
  }
}
