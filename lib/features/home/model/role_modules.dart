import 'package:eerl_app/features/local_data/model/eerl_models.dart';

/// Which screens the office allows the active role: the module keys of
/// `my_roles.modules` (the docs: "show an entry only if its module key is in
/// the active role's modules").
///
/// A tile or menu entry asks [allows] with its key. While the list is not
/// read yet, or when the server sent none, nothing is hidden.
class RoleModules {
  const RoleModules(this._keys);

  /// Nothing is hidden.
  const RoleModules.all() : _keys = null;

  /// The modules of the roles among [roles] whose key is one of [roleKeys].
  factory RoleModules.of(Iterable<MyRoleModel> roles, Set<String> roleKeys) {
    final keys = <String>{
      for (final role in roles)
        if (roleKeys.contains(role.roleKey.trim().toUpperCase()))
          for (final module in role.modules) module.trim().toUpperCase(),
    };
    return RoleModules(keys.isEmpty ? null : keys);
  }

  final Set<String>? _keys;

  bool allows(String module) => _keys == null || _keys.contains(module);

  static const supervisorRoleKeys = {'SUPERVISOR'};
  static const agentRoleKeys = {'AGENT', 'COLLECTION_AGENT'};
}
