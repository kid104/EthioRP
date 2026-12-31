import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';

class AppsDatasource {
  static const String _base = '${ApiConfig.baseUrl}/api/apps';

  Future<Map<String, bool>> fetchModuleStates() async {
    final response = await http.get(Uri.parse(_base));
    if (response.statusCode == 200) {
      final raw = jsonDecode(response.body) as Map<String, dynamic>;
      return raw.map((key, value) => MapEntry(key, value == true));
    }
    throw Exception('Failed to load module states (${response.statusCode}).');
  }

  Future<bool> setModuleState(String key, bool installed) async {
    final response = await http.put(
      Uri.parse('$_base/$key'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'installed': installed}),
    );
    if (response.statusCode == 200) {
      final raw = jsonDecode(response.body) as Map<String, dynamic>;
      return raw['installed'] == true;
    }
    throw Exception('Failed to update module state (${response.statusCode}).');
  }
}
