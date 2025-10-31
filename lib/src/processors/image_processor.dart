import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../config/notification_config.dart';
import '../config/notification_constants.dart';
import '../exceptions/notification_exception.dart';

/// Helper class for image processing operations
class ImageProcessor {
  final Dio _dio;
  final NotificationConfig _config;

  ImageProcessor(this._dio, this._config);

  /// Validates if a string is a base64 encoded image
  bool isBase64Image(String? value) {
    if (value == null || value.isEmpty) return false;

    final cleanedValue = _removeDataUriPrefix(value);
    final base64Regex = RegExp(r'^[A-Za-z0-9+/=]+$');

    return base64Regex.hasMatch(cleanedValue) &&
        cleanedValue.length >= _config.minBase64Length;
  }

  /// Removes data URI prefix from base64 string
  String _removeDataUriPrefix(String value) {
    if (value.contains(',')) {
      return value.split(',').last;
    }
    return value;
  }

  /// Detects image format from magic bytes (file signatures)
  ///
  /// Checks the first few bytes of the image data to determine the format.
  /// Supports: PNG, GIF, JPEG, and WebP (converted to JPG for iOS compatibility).
  String detectImageFormat(Uint8List bytes) {
    if (bytes.length < NotificationConstants.minBytesForFormatDetection) {
      return 'jpg';
    }

    // PNG signature check
    if (_matchesSignature(bytes, NotificationConstants.pngSignature, 0)) {
      return 'png';
    }

    // GIF signature check
    if (_matchesSignature(bytes, NotificationConstants.gifSignature, 0)) {
      return 'gif';
    }

    // JPEG signature check
    if (_matchesSignature(bytes, NotificationConstants.jpegSignature, 0)) {
      return 'jpg';
    }

    // WebP signature check (RIFF header + WEBP footer)
    if (bytes.length >= NotificationConstants.minBytesForWebpDetection &&
        _matchesSignature(bytes, NotificationConstants.webpSignature, 0) &&
        _matchesSignature(
          bytes,
          NotificationConstants.webpFooter,
          NotificationConstants.webpFooterOffset,
        )) {
      // Convert WebP to JPG for iOS compatibility (iOS doesn't support WebP)
      return 'jpg';
    }

    return 'jpg'; // Default fallback
  }

  /// Checks if bytes match a signature at a given offset
  bool _matchesSignature(Uint8List bytes, List<int> signature, int offset) {
    if (bytes.length < offset + signature.length) return false;

    for (int i = 0; i < signature.length; i++) {
      if (bytes[offset + i] != signature[i]) return false;
    }
    return true;
  }

  /// Detects file extension from URL
  String detectExtensionFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final path = uri.path.toLowerCase();

      for (final ext in _config.supportedImageExtensions) {
        if (path.endsWith('.$ext')) {
          return ext == 'jpeg' ? 'jpg' : ext;
        }
      }
    } catch (_) {
      // Fall through to default
    }
    return 'jpg';
  }

  /// Detects extension from Content-Type header
  String detectExtensionFromContentType(String? contentType) {
    if (contentType == null) return 'jpg';

    final lowerContentType = contentType.toLowerCase();
    if (lowerContentType.contains('png')) return 'png';
    if (lowerContentType.contains('gif')) return 'gif';

    return 'jpg';
  }

  /// Downloads image from URL
  Future<String?> downloadImage(String imageUrl) async {
    try {
      final response = await _dio.get<List<int>>(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.data == null) return null;

      final directory = await getTemporaryDirectory();
      final extension = _detectExtension(imageUrl, response);
      final fileName = _generateFileName(extension);
      final filePath = '${directory.path}/$fileName';

      final file = File(filePath);
      await file.writeAsBytes(response.data!);

      return filePath;
    } catch (e) {
      throw NotificationException('Failed to download image: $imageUrl', e);
    }
  }

  /// Saves base64 image to file
  Future<String?> saveBase64Image(String base64String) async {
    try {
      final cleanedBase64 = _removeDataUriPrefix(base64String);
      final bytes = base64Decode(cleanedBase64);
      final extension = detectImageFormat(bytes);

      final directory = await getTemporaryDirectory();
      final fileName = _generateFileName(extension);
      final filePath = '${directory.path}/$fileName';

      final file = File(filePath);
      await file.writeAsBytes(bytes);

      return filePath;
    } catch (e) {
      throw NotificationException('Failed to save base64 image', e);
    }
  }

  /// Detects extension from URL and response headers
  String _detectExtension(String imageUrl, Response<List<int>> response) {
    // Try Content-Type first (more reliable)
    final contentType = response.headers.value('content-type');
    if (contentType != null) {
      final ext = detectExtensionFromContentType(contentType);
      if (ext != 'jpg') return ext;
    }

    // Fall back to URL path
    return detectExtensionFromUrl(imageUrl);
  }

  /// Generates unique file name with extension
  /// Uses timestamp to ensure uniqueness and prevent file conflicts
  String _generateFileName(String extension) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'notification_$timestamp.$extension';
  }

  /// Validates if file extension is supported by iOS
  bool isValidIOSExtension(String? filePath) {
    if (filePath == null) return false;

    final lowerPath = filePath.toLowerCase();
    return _config.supportedImageExtensions.any(
      (ext) => lowerPath.endsWith('.$ext'),
    );
  }
}
