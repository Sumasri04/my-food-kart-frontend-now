// import 'dart:convert';
// import 'package:http/http.dart' as http;
//
// // inside SignInScreenState
// late Future<String> loginImageUrl;
//
// @override
// void initState() {
//   super.initState();
//   loginImageUrl = fetchLoginImage();
// }
//
// // Fetch image from API
// Future<String> fetchLoginImage() async {
//   final response = await http.get(Uri.parse('https://6kart.in/api/v1/login-page/image'));
//   if (response.statusCode == 200) {
//     final data = json.decode(response.body);
//     return data['data']['image_url'] ?? '';
//   } else {
//     throw Exception('Failed to load login image');
//   }
// }
