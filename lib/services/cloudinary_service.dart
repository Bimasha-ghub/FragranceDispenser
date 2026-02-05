import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class CloudinaryService {
  // TODO: Replace these with your actual Cloudinary credentials
  // Sign up at https://cloudinary.com/ to get your credentials
  static const String cloudName = 'dh049qtjb'; // Replace with your cloud name
  static const String uploadPreset = 'fragrance'; // Replace with your upload preset
  
  // Cloudinary upload endpoint
  static String get uploadUrl => 'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

  /// Upload an image file to Cloudinary
  /// Returns the secure URL of the uploaded image
  Future<String> uploadImage(File imageFile) async {
    try {
      // Create multipart request
      final request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
      
      // Add upload preset (required for unsigned uploads)
      request.fields['upload_preset'] = uploadPreset;
      
      // Add the image file
      request.files.add(await http.MultipartFile.fromPath(
        'file',
        imageFile.path,
      ));
      
      // Optional: Add additional parameters
      request.fields['folder'] = 'fragrance_scents'; // Organize uploads in a folder
      
      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      // Check if upload was successful
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final secureUrl = jsonResponse['secure_url'] as String;
        return secureUrl;
      } else {
        throw Exception('Upload failed with status ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to upload image to Cloudinary: $e');
    }
  }

  /// Upload an image from bytes (useful for web)
  Future<String> uploadImageFromBytes(List<int> imageBytes, String filename) async {
    try {
      // Create multipart request
      final request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
      
      // Add upload preset
      request.fields['upload_preset'] = uploadPreset;
      
      // Add the image bytes
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: filename,
      ));
      
      // Optional: Add additional parameters
      request.fields['folder'] = 'fragrance_scents';
      
      // Send the request
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      // Check if upload was successful
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final secureUrl = jsonResponse['secure_url'] as String;
        return secureUrl;
      } else {
        throw Exception('Upload failed with status ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to upload image to Cloudinary: $e');
    }
  }

  /// Delete an image from Cloudinary (requires authenticated API)
  /// This is a placeholder - implement with your backend API
  Future<bool> deleteImage(String publicId) async {
    try {
      // Note: Deletion requires authentication
      // Implement this through your backend API with proper credentials
      // For now, return true as a placeholder
      return true;
    } catch (e) {
      throw Exception('Failed to delete image from Cloudinary: $e');
    }
  }

  /// Extract public ID from Cloudinary URL
  String? extractPublicId(String cloudinaryUrl) {
    try {
      final uri = Uri.parse(cloudinaryUrl);
      final pathSegments = uri.pathSegments;
      
      // Find 'upload' segment and get everything after version
      final uploadIndex = pathSegments.indexOf('upload');
      if (uploadIndex != -1 && uploadIndex + 2 < pathSegments.length) {
        // Skip 'upload' and version (v1234567890)
        final publicIdParts = pathSegments.sublist(uploadIndex + 2);
        final publicIdWithExtension = publicIdParts.join('/');
        
        // Remove file extension
        final lastDotIndex = publicIdWithExtension.lastIndexOf('.');
        if (lastDotIndex != -1) {
          return publicIdWithExtension.substring(0, lastDotIndex);
        }
        return publicIdWithExtension;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Validate Cloudinary configuration
  bool isConfigured() {
    return cloudName != 'YOUR_CLOUD_NAME' && uploadPreset != 'YOUR_UPLOAD_PRESET';
  }
}
