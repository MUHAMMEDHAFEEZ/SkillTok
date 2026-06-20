import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

String parseError(dynamic error) {
  if (error is DioException) {
    final errMsg = error.message ?? '';
    final underlying = error.error;
    debugPrint('[API Error] type=${error.type} msg=$errMsg response=${error.response?.data}');
    if (underlying != null) {
      debugPrint('[API Error] underlying=${underlying.runtimeType}: $underlying');
    }

    if (error.response?.data is Map) {
      final data = error.response!.data as Map;
      if (data.containsKey('error')) return data['error'].toString();
      if (data.containsKey('detail')) return data['detail'].toString();
    }
    if (error.response?.data is String) return error.response!.data;

    if (underlying != null) {
      final s = underlying.toString();
      if (s.contains('HandshakeException') || s.contains('TlsException')) {
        return 'SSL error — check your connection or switch to a different network.';
      }
      if (s.contains('SocketException')) return 'Cannot reach server. Check your connection.';
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timed out.';
      case DioExceptionType.receiveTimeout:
        return 'Server not responding.';
      case DioExceptionType.connectionError:
        if (errMsg.contains('HandshakeException')) return 'SSL error — check your connection or switch to a different network.';
        return 'Cannot reach server. Check your connection.';
      case DioExceptionType.badResponse:
        return 'Server error (${error.response?.statusCode}).';
      default:
        return errMsg.isNotEmpty ? errMsg : 'Something went wrong.';
    }
  }
  return error.toString();
}

void showError(BuildContext context, dynamic error) {
  final msg = parseError(error);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red.shade800,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: SnackBarAction(
          label: 'Dismiss',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
}
