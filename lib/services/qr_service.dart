import 'dart:math';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class QRService {
  // Generate unique QR token
  static String generateQRToken(String subscriptionId, String userId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    final random = Random().nextInt(999999).toString().padLeft(6, '0');
    final data = '$subscriptionId-$userId-$timestamp-$random';
    
    // Generate hash
    final bytes = utf8.encode(data);
    final hash = sha256.convert(bytes);
    
    return hash.toString();
  }

  // Validate QR token format
  static bool isValidQRToken(String token) {
    // Check if token is a valid SHA-256 hash (64 characters)
    final hashRegex = RegExp(r'^[a-f0-9]{64}$');
    return hashRegex.hasMatch(token);
  }

  // Create QR data string (just the token, server validates)
  static String createQRData(String qrToken) {
    return qrToken;
  }

  // Parse QR data (extract token)
  static String parseQRData(String qrData) {
    return qrData.trim();
  }
}

