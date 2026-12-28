import 'package:flutter/foundation.dart';
import '../../features/contacts/models/contact_model.dart';
import '../../features/employees/models/employee_model.dart';
import '../../features/inventory/models/product_model.dart';
import '../../features/inventory/models/transfer_models.dart';
import '../../features/inventory/models/warehouse_models.dart';
import '../../features/purchase/models/purchase_models.dart';

/// Shared in-memory caches so modules do not re-fetch entire lists when
/// navigating back, editing records, or switching tabs.
///
/// Only the initial load (or an explicit ReloadIconButton tap) hits the API;
/// creates/updates upsert the single returned record in place, and deletes
/// remove it locally.

/// Topics representing cross-page / cross-module data dependencies.
///
/// Whenever an action mutates data that affects another page (for example,
/// confirming a Purchase Order creates a Receipt in Inventory), call
/// [AppStores.markDirty] with the affected topics. Pages only re-fetch when
/// their topic's version has increased since their last load.
enum DataTopic {
  contacts,
  employeesList,
  employeesDepartments,
  employeesSkills,
  inventoryOverview,
  inventoryTransfers,
  inventoryProducts,
  inventoryPhysical,
  inventoryReplenishment,
  inventoryMoves,
  inventoryWarehouses,
  inventoryLocations,
  inventoryOperationTypes,
  purchaseOrders,
  purchasePricelists,
  purchaseVendors,
}

class AppStores {
  AppStores._();

  static final ContactsStore contacts = ContactsStore();
  static final EmployeesStore employees = EmployeesStore();
  static final InventoryStore inventory = InventoryStore();
  static final PurchaseStore purchase = PurchaseStore();

  static final Map<DataTopic, int> _versions = {
    for (final t in DataTopic.values) t: 0,
  };

  /// Current version counter for [topic].
  static int versionOf(DataTopic topic) => _versions[topic] ?? 0;

  /// Returns true if [topic] has been marked dirty since [seenVersion].
  static bool isDirty(DataTopic topic, int seenVersion) =>
      versionOf(topic) > seenVersion;

  /// Marks one or more [topics] as changed so dependent pages reload
  /// on their next visit (without reloading unaffected pages).
  static void markDirty(Iterable<DataTopic> topics) {
    for (final t in topics) {
      _versions[t] = (_versions[t] ?? 0) + 1;
    }
  }

}

class ContactsStore extends ChangeNotifier {
  List<ContactModel> items = [];
  bool hasLoaded = false;

  void replaceAll(List<ContactModel> list) {
    items = List<ContactModel>.from(list);
    hasLoaded = true;
    notifyListeners();
  }

  void upsert(ContactModel contact) {
    final idx = items.indexWhere((c) => c.id != null && c.id == contact.id);
    if (idx != -1) {
      items[idx] = contact;
    } else {
      items.insert(0, contact);
    }
    notifyListeners();
  }

  void removeById(int id) {
    items.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}

class EmployeesStore extends ChangeNotifier {
  List<EmployeeModel> items = [];
  List<DepartmentModel> departments = [];
  List<EmployeeSkillModel> skillsInventory = [];
  bool hasLoaded = false;

  void replaceAll({
    required List<EmployeeModel> employees,
    required List<DepartmentModel> departments,
    required List<EmployeeSkillModel> skillsInventory,
  }) {
    items = List<EmployeeModel>.from(employees);
    this.departments = List<DepartmentModel>.from(departments);
    this.skillsInventory = List<EmployeeSkillModel>.from(skillsInventory);
    hasLoaded = true;
    notifyListeners();
  }

  void upsert(EmployeeModel employee) {
    final idx = items.indexWhere((e) => e.id != null && e.id == employee.id);
    if (idx != -1) {
      items[idx] = employee;
    } else {
      items.insert(0, employee);
    }
    notifyListeners();
  }

  void removeById(int id) {
    items.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}

class InventoryStore extends ChangeNotifier {
  List<ProductModel> products = [];
  List<OperationTypeModel> operationTypes = [];
  List<StockLocationModel> locations = [];
  bool hasLoadedProducts = false;
  bool hasLoadedLookups = false;

  void replaceProducts(List<ProductModel> list) {
    products = List<ProductModel>.from(list);
    hasLoadedProducts = true;
    notifyListeners();
  }

  void upsertProduct(ProductModel product) {
    final idx = products.indexWhere((p) => p.id != null && p.id == product.id);
    if (idx != -1) {
      products[idx] = product;
    } else {
      products.insert(0, product);
    }
    notifyListeners();
  }

  void removeProductById(int id) {
    products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  void replaceLookups({
    required List<OperationTypeModel> operationTypes,
    required List<StockLocationModel> locations,
  }) {
    this.operationTypes = List<OperationTypeModel>.from(operationTypes);
    this.locations = List<StockLocationModel>.from(locations);
    hasLoadedLookups = true;
    notifyListeners();
  }
}

class PurchaseStore extends ChangeNotifier {
  List<PurchaseOrderModel> orders = [];
  PurchaseKpiModel kpis = const PurchaseKpiModel();
  bool hasLoaded = false;

  void replaceAll({
    required List<PurchaseOrderModel> orders,
    required PurchaseKpiModel kpis,
  }) {
    this.orders = List<PurchaseOrderModel>.from(orders);
    this.kpis = kpis;
    hasLoaded = true;
    notifyListeners();
  }

  void upsertOrder(PurchaseOrderModel order) {
    final idx = orders.indexWhere((o) => o.id != null && o.id == order.id);
    if (idx != -1) {
      orders[idx] = order;
    } else {
      orders.insert(0, order);
    }
    notifyListeners();
  }

  void removeOrderById(int id) {
    orders.removeWhere((o) => o.id == id);
    notifyListeners();
  }
}
