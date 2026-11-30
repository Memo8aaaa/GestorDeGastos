import 'package:firebase_auth/firebase_auth.dart';

/// Traduce errores de Firebase Auth a mensajes genéricos para el usuario.
/// No revela si un correo existe ni detalles internos (OWASP).
String mensajeErrorAuth(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'El correo no es válido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'Correo o contraseña incorrectos.';
      case 'email-already-in-use':
        return 'No se pudo crear la cuenta con ese correo.';
      case 'weak-password':
        return 'La contraseña es demasiado débil.';
      case 'too-many-requests':
        return 'Demasiados intentos. Inténtalo más tarde.';
      case 'network-request-failed':
        return 'Sin conexión. Revisa tu red.';
      case 'user-disabled':
        return 'Esta cuenta no está disponible.';
    }
  }
  return 'Ocurrió un error. Inténtalo de nuevo.';
}

final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validarEmail(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Ingresa tu correo.';
  if (v.length > 254 || !_emailRegex.hasMatch(v)) return 'Correo no válido.';
  return null;
}

/// Errores típicos de dominio -> dominio correcto.
const Map<String, String> _dominiosMalEscritos = {
  'gamil.com': 'gmail.com',
  'gmal.com': 'gmail.com',
  'gmial.com': 'gmail.com',
  'gmai.com': 'gmail.com',
  'gmaill.com': 'gmail.com',
  'gnail.com': 'gmail.com',
  'gmail.co': 'gmail.com',
  'gmail.con': 'gmail.com',
  'gmail.cm': 'gmail.com',
  'hotmal.com': 'hotmail.com',
  'hotmial.com': 'hotmail.com',
  'hotmai.com': 'hotmail.com',
  'hotmail.co': 'hotmail.com',
  'hotmail.con': 'hotmail.com',
  'hotmal.es': 'hotmail.es',
  'yaho.com': 'yahoo.com',
  'yahooo.com': 'yahoo.com',
  'yahoo.co': 'yahoo.com',
  'yahoo.con': 'yahoo.com',
  'outlok.com': 'outlook.com',
  'outllok.com': 'outlook.com',
  'outlook.co': 'outlook.com',
  'outlook.con': 'outlook.com',
};

/// Si el dominio del correo parece mal escrito, devuelve el correo corregido.
String? sugerirCorreo(String email) {
  final e = email.trim().toLowerCase();
  final at = e.lastIndexOf('@');
  if (at <= 0) return null;
  final correcto = _dominiosMalEscritos[e.substring(at + 1)];
  return correcto == null ? null : '${e.substring(0, at)}@$correcto';
}

String? validarPassword(String? value) {
  final v = value ?? '';
  if (v.isEmpty) return 'Ingresa tu contraseña.';
  if (v.length < 6) return 'Mínimo 6 caracteres.';
  if (v.length > 128) return 'Máximo 128 caracteres.';
  return null;
}
