import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ProfileController {
  final String userId;
  final String baseUrl = "http://192.168.1.13:3000/api";
  final String cloudName = "dkhkoa6wd";
  final String uploadPreset = "unsigned_preset";

  ProfileController(this.userId);

  Future<Map<String, dynamic>?> getUserProfile() async {
    final response = await http.get(Uri.parse('$baseUrl/profile/$userId'));
    if (response.statusCode == 200) return jsonDecode(response.body);
    return null;
  }

  Future<bool> updateProfile({
    String? username,
    String? email,
    String? oldPassword,
    String? newPassword,
    String? confirmPassword,
    String? avatarUrl,
  }) async {
    final body = <String, dynamic>{};
    if (username != null) body['username'] = username;
    if (email != null) body['email'] = email;
    if (oldPassword != null) body['oldPassword'] = oldPassword;
    if (newPassword != null) body['newPassword'] = newPassword;
    if (confirmPassword != null) body['confirmPassword'] = confirmPassword;
    if (avatarUrl != null) body['avatarUrl'] = avatarUrl;

    if (body.isEmpty) return false;

    final response = await http.put(
      Uri.parse('$baseUrl/profile/$userId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    return response.statusCode == 200;
  }

  Future<File?> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    return picked != null ? File(picked.path) : null;
  }

  Future<String?> uploadImageToCloudinary(File imageFile) async {
    final uri = Uri.parse("https://api.cloudinary.com/v1_1/$cloudName/image/upload");
    final request = http.MultipartRequest('POST', uri);
    request.fields['upload_preset'] = uploadPreset;
    request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final response = await request.send();
    if (response.statusCode == 200) {
      final resStr = await response.stream.bytesToString();
      final data = jsonDecode(resStr);
      return data['secure_url'];
    } else {
      print("Cloudinary upload failed: ${response.statusCode}");
      return null;
    }
  }

  String getStaticProfileImage() => 'assets/images/default_avatar.png';
}
