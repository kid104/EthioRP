import '../datasource/contacts_datasource.dart';
import '../models/contact_model.dart';

class ContactsService {
  final ContactsDatasource _ds;

  ContactsService({ContactsDatasource? datasource})
    : _ds = datasource ?? ContactsDatasource();

  Future<List<ContactModel>> listContacts({String? query, String? type}) =>
      _ds.getContacts(query: query, type: type);

  Future<ContactModel> saveContact(ContactModel contact) => contact.id == null
      ? _ds.createContact(contact)
      : _ds.updateContact(contact.id!, contact);

  Future<void> archiveContact(int id) => _ds.archiveContact(id);

  Future<void> unarchiveContact(int id) => _ds.unarchiveContact(id);

  Future<List<ContactModel>> getChildren(int parentId) =>
      _ds.getChildren(parentId);

  Future<ContactModel> createChildContact(int parentId, ContactModel child) =>
      _ds.createChildContact(parentId, child);
}
