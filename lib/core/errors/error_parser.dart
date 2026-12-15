import 'package:dio/dio.dart';
import 'app_exception.dart';

class ErrorParser {
  static String message(dynamic error) => parse(error).message;

  static AppException parse(dynamic error) {
    if (error is AppException) return error;

    if (error is DioException) {
      if (error.error is AppException) return error.error as AppException;

      final statusCode = error.response?.statusCode;
      final data = error.response?.data;

      if (data is Map) {
        final validationMsg = _extractValidationError(data["errors"]);
        if (validationMsg != null) {
          return AppException(
            message: validationMsg,
            code: statusCode,
          );
        }

        final detailError = data["error"]?.toString();
        if (detailError != null && detailError.trim().isNotEmpty) {
          final friendlyDetail = _matchFriendlyError(null, detailError);
          if (friendlyDetail != null) {
            return AppException(
              message: friendlyDetail,
              code: statusCode,
            );
          }
        }

        final msg = data["message"] ?? data["Message"] ?? data["error"];
        if (msg != null &&
            msg.toString().trim().isNotEmpty &&
            msg.toString().trim().toLowerCase() != 'forbidden') {
          final text = msg.toString();
          return AppException(
            message: _friendlyValidationMessage(null, text),
            code: statusCode,
          );
        }
      }

      return AppException(
        message: _mapDioError(error),
        code: statusCode,
      );
    }

    if (error is String && error.trim().isNotEmpty) {
      return AppException(message: error);
    }

    if (error is Exception) {
      final raw = error.toString();
      final cleaned = raw.startsWith('Exception: ') ? raw.substring(11) : raw;
      if (cleaned.trim().isNotEmpty) {
        return AppException(message: cleaned);
      }
    }

    return AppException(
      message:
          "Terjadi kesalahan pada sistem. Silakan coba kembali nanti atau hubungi administrator",
    );
  }

  static String _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return "Koneksi timeout. Periksa jaringan Anda.";

      case DioExceptionType.badResponse:
        return _mapStatusCode(e.response?.statusCode);

      case DioExceptionType.cancel:
        return "Permintaan dibatalkan.";

      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return "Tidak dapat menjangkau server. Periksa koneksi internet Anda.";

      default:
        return "Terjadi kesalahan tak terduga. Coba lagi nanti.";
    }
  }

  static String _mapStatusCode(int? statusCode) {
    switch (statusCode) {
      case 400:
        return "Permintaan tidak valid.";
      case 401:
        return "Sesi Anda telah berakhir. Silakan login kembali.";
      case 403:
        return "Anda tidak memiliki akses untuk fitur atau data ini.";
      case 404:
        return "Data tidak ditemukan.";
      case 422:
        return "Data yang dikirim tidak valid.";
      case 500:
      case 502:
      case 503:
        return "Terjadi kesalahan pada server. Silakan coba lagi nanti.";
      default:
        return "Server mengirim respons yang tidak valid.";
    }
  }

  static String? _extractValidationError(dynamic errors) {
    if (errors is Map) {
      for (final entry in errors.entries) {
        final key = entry.key.toString();
        final value = entry.value;
        String? raw;
        if (value is List && value.isNotEmpty) {
          raw = value.first?.toString();
        } else if (value != null) {
          raw = value.toString();
        }
        if (raw != null && raw.trim().isNotEmpty) {
          return _friendlyValidationMessage(key, raw.trim());
        }
      }
    } else if (errors is List && errors.isNotEmpty) {
      final raw = errors.first?.toString();
      if (raw != null && raw.trim().isNotEmpty) {
        return _friendlyValidationMessage(null, raw.trim());
      }
    }
    return null;
  }

  static String? _matchFriendlyError(String? field, String message) {
    final lowerMsg = message.toLowerCase();
    final isAnimalCode =
        (field?.toLowerCase() == 'animal_code') ||
        lowerMsg.contains('animal_code') ||
        lowerMsg.contains('animal code') ||
        lowerMsg.contains('kode hewan');
    final isDuplicate =
        lowerMsg.contains('taken') ||
        lowerMsg.contains('already') ||
        lowerMsg.contains('duplicate') ||
        lowerMsg.contains('sudah') ||
        lowerMsg.contains('23505') ||
        lowerMsg.contains('unique violation');

    if (isAnimalCode && isDuplicate) {
      return 'Kode hewan sudah digunakan, silakan gunakan kode lain.';
    }
    return null;
  }

  static String _friendlyValidationMessage(String? field, String message) {
    return _matchFriendlyError(field, message) ?? message;
  }
}
