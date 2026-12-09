import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

/// Cloudinary config — set these from your Cloudinary dashboard.
/// Dashboard → Upload → Upload presets → create an *unsigned* preset.
class CloudinaryConfig {
  CloudinaryConfig._();

  /// e.g. `demo` or `dxxxxx`
  static const cloudName = 'xut1acpp';

  /// e.g. `wedding_app_unsigned`
  static const uploadPreset = 'wedding_app_unsigned';
}

/// Pick images (gallery / web file dialog) and upload to **Cloudinary**.
/// Firebase Auth is still required so only signed-in users can upload.
/// Firestore keeps only the returned URLs (`photoUrls`, `imageUrl`, …).
class ImageUploadService {
  ImageUploadService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Maximum upload size. Cloudinary upload presets have no
  /// per-preset file size limit, so the app enforces this limit
  /// before anything leaves the phone.
  static const int maxUploadBytes = 5 * 1024 * 1024;

  Future<XFile?> pickSingleImage() {
    return _picker.pickImage(
      source: ImageSource.gallery,
      // 1280px / quality 80 keeps a photo near 150KB instead of
      // several MB, so the free Cloudinary credits last much longer.
      imageQuality: 80,
      maxWidth: 1280,
    );
  }

  Future<List<XFile>> pickMultipleImages({int maxImages = 8}) async {
    final files = await _picker.pickMultiImage(
      imageQuality: 80,
      maxWidth: 1280,
      limit: maxImages,
    );
    return files;
  }

  /// Upload one image to Cloudinary. Returns `secure_url`.
  /// [folder] e.g. `vendors/portfolio` or `weddings/invitations`.
  Future<String> uploadXFile({
    required XFile file,
    required String folder,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      throw StateError('Must be signed in to upload images.');
    }
    if (CloudinaryConfig.cloudName == 'YOUR_CLOUD_NAME' ||
        CloudinaryConfig.uploadPreset == 'YOUR_UPLOAD_PRESET') {
      throw StateError(
        'Set CloudinaryConfig.cloudName and uploadPreset in '
        'lib/core/utils/image_upload_service.dart',
      );
    }

    final bytes = await file.readAsBytes();
    // The picker already compresses to about 150 KB, but a file that
    // still exceeds the limit is refused here, before any upload.
    if (bytes.length > maxUploadBytes) {
      throw StateError('Photo is too large. Pick a smaller photo.');
    }
    final name = file.name.isNotEmpty
        ? file.name.replaceAll(RegExp(r'[^\w\.\-]'), '_')
        : 'image.jpg';

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
      ..fields['folder'] = folder
      ..fields['context'] = 'uploadedBy=$uid'
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: name,
        ),
      );

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Cloudinary upload failed (${response.statusCode}): ${response.body}',
      );
    }

    final map = jsonDecode(response.body) as Map<String, dynamic>;
    final url = map['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw Exception('Cloudinary response missing secure_url');
    }
    return url;
  }

  Future<List<String>> uploadMany({
    required List<XFile> files,
    required String folder,
  }) async {
    final urls = <String>[];
    for (final f in files) {
      urls.add(await uploadXFile(file: f, folder: folder));
    }
    return urls;
  }
}
