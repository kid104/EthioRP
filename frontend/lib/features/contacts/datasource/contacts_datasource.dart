import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/api_config.dart';
import '../models/contact_model.dart';

class ContactsDatasource {
  static const String _base = '${ApiConfig.baseUrl}/api/contacts';

  Future<List<ContactModel>> getContacts({String? query, String? type}) async {
    final params = <String, String>{};
    if (query != null && query.isNotEmpty) params['q'] = query;
    if (type != null && type.isNotEmpty && type != 'all') params['type'] = type;

    final uri = Uri.parse(_base).replace(
      queryParameters: params.isEmpty ? null : params,
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((e) => ContactModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load contacts (${response.statusCode}).');
  }

  Future<ContactModel> createContact(ContactModel contact) async {
    final response = await http.post(
      Uri.parse(_base),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(contact.toJson()),
    );
    if (response.statusCode == 201) {
      return ContactModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('Failed to create contact (${response.statusCode}).');
  }

  Future<ContactModel> updateContact(int id, ContactModel contact) async {
    final response = await http.put(
      Uri.parse('$_base/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(contact.toJson()),
    );
    if (response.statusCode == 200) {
      return ContactModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('Failed to update contact (${response.statusCode}).');
  }

  Future<void> archiveContact(int id) async {
    final response = await http.delete(Uri.parse('$_base/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to archive contact (${response.statusCode}).');
    }
  }

  Future<List<ContactModel>> getChildren(int parentId) async {
    final response = await http.get(Uri.parse('$_base/$parentId/children'));
    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((e) => ContactModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load child contacts (${response.statusCode}).');
  }

  Future<ContactModel> createChildContact(int parentId, ContactModel child) async {
    final response = await http.post(
      Uri.parse('$_base/$parentId/children'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(child.toJson()),
    );
    if (response.statusCode == 201) {
      return ContactModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('Failed to add contact (${response.statusCode}).');
  }

  Future<void> unarchiveContact(int id) async {
    final response = await http.put(Uri.parse('$_base/$id/unarchive'));
    if (response.statusCode != 200) {
      throw Exception('Failed to restore contact (${response.statusCode}).');
    }
  }
  Future<void> deleteContactPermanently(int id) async {
    final res = await http.delete(Uri.parse('$_base/$id/permanent'));
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception(
        'Failed to delete contact permanently (${res.statusCode})',
      );
    }
  }
}
