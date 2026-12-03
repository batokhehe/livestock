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
        final msg = data["message"] ?? data["Message"] ?? data["error"];
        if (msg != null &&
            msg.toString().trim().isNotEmpty &&
            msg.toString().trim().toLowerCase() != 'forbidden') {
          return AppException(
            message: msg.toString(),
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
}
