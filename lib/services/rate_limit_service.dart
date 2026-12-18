import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Result of a rate limit check
class RateLimitResult {
  final bool allowed;
  final int? remaining;
  final DateTime? resetAt;
  final Duration? retryAfter;
  final String? message;

  RateLimitResult({
    required this.allowed,
    this.remaining,
    this.resetAt,
    this.retryAfter,
    this.message,
  });

  factory RateLimitResult.fromMap(Map<String, dynamic> map) {
    return RateLimitResult(
      allowed: map['allowed'] as bool? ?? false,
      remaining: map['remaining'] as int?,
      resetAt: map['resetAt'] != null ? DateTime.parse(map['resetAt'] as String) : null,
      retryAfter: map['retryAfter'] != null ? Duration(milliseconds: map['retryAfter'] as int) : null,
      message: map['message'] as String?,
    );
  }
}

/// Service for interacting with Cloud Functions rate limits
class RateLimitService {
  final FirebaseFunctions? _functions;
  final FirebaseAuth? _auth;

  RateLimitService({
    FirebaseFunctions? firebaseFunctions,
    FirebaseAuth? auth,
  })  : _functions = firebaseFunctions,
        _auth = auth;

  /// Initialize with default Firebase app instances
  factory RateLimitService.withDefaults() {
    return RateLimitService(
      firebaseFunctions: FirebaseFunctions.instance,
      auth: FirebaseAuth.instance,
    );
  }

  /// Check login attempt rate limit before allowing Firebase Auth sign-in.
  /// Throws [RateLimitError] if rate limit is exceeded.
  Future<Map<String, dynamic>> checkLoginAttempt({
    required String email,
  }) async {
    if (_functions == null) {
      throw Exception('Firebase Functions not initialized');
    }

    final func = _functions!.httpsCallable('checkLoginAttempt');

    try {
      final response = await func.call(<String, dynamic>{
        'email': email,
      });

      final data = response.data as Map<String, dynamic>?;
      if (data != null) {
        return data ?? {'allowed': true};
      }
      return {'allowed': true};
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        final retryAfter = e.details?['retryAfter'] != null
            ? Duration(milliseconds: e.details['retryAfter'] as int)
            : _estimateRetryAfter(policy: 'login_attempts');

        throw RateLimitError.exceeded(
          message: e.message ?? 'Rate limit exceeded',
          retryAfter: retryAfter,
        );
      }

      throw Exception(e.message ?? 'Function error');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  /// Estimate retry time based on policy
  Duration _estimateRetryAfter({required String policy}) {
    switch (policy) {
      case 'login_attempts':
        return const Duration(minutes: 10);
      case 'emergency_request':
        return const Duration(minutes: 10);
      case 'blood_request':
        return const Duration(hours: 1);
      case 'notification_send':
        return const Duration(minutes: 1);
      default:
        return const Duration(minutes: 1);
    }
  }

  /// Human-readable rate limit status
  String getStatusMessage(RateLimitResult result) {
    if (result.allowed) {
      if (result.remaining != null) {
        return '${result.remaining} ${result.remaining == 1 ? 'request' : 'requests'} remaining';
      }
      return 'No limit';
    }

    if (result.retryAfter != null) {
      final seconds = result.retryAfter!.inSeconds.remainder(60);
      final minutes = result.retryAfter!.inMinutes.remainder(60);
      final hours = result.retryAfter!.inHours.remainder(24);

      final parts = <String>[];
      if (hours > 0) parts.add('$hours hour${hours > 1 ? 's' : ''}');
      if (minutes > 0) parts.add('$minutes minute${minutes > 1 ? 's' : ''}');
      if (seconds > 0 || parts.isEmpty)
        parts.add('$seconds second${seconds != 1 ? 's' : ''}');

      return 'Try again in ${parts.join(', ')}';
    }

    return 'Rate limit exceeded';
  }
}

/// Specific rate limit error types
class RateLimitError {
  final String message;
  final Duration? retryAfter;
  final String? code;

  RateLimitError({
    required this.message,
    this.retryAfter,
    this.code,
  });

  factory RateLimitError.notAuthenticated() => RateLimitError(
        message: 'User not authenticated',
        retryAfter: null,
        code: 'unauthenticated',
      );

  factory RateLimitError.exceeded({
    required String message,
    required Duration retryAfter,
  }) =>
      RateLimitError(
        message: message,
        retryAfter: retryAfter,
        code: 'rate-exceeded',
      );

  factory RateLimitError.other({
    required String message,
  }) =>
      RateLimitError(
        message: message,
        retryAfter: null,
        code: 'other',
      );

  /// Human-readable message
  String get displayMessage {
    if (retryAfter != null) {
      final seconds = retryAfter!.inSeconds.remainder(60);
      final minutes = retryAfter!.inMinutes.remainder(60);
      final hours = retryAfter!.inHours.remainder(24);

      final parts = <String>[];
      if (hours > 0) parts.add('$hours hour${hours > 1 ? 's' : ''}');
      if (minutes > 0) parts.add('$minutes minute${minutes > 1 ? 's' : ''}');
      if (seconds > 0 || parts.isEmpty)
        parts.add('$seconds second${seconds != 1 ? 's' : ''}');

      return 'Rate limit exceeded. ${parts.isEmpty ? '' : 'Wait $parts then try again.'}';
    }

    return message;
  }
}