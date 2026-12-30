import 'package:flutter/widgets.dart';

import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';

import '../model/role_modules.dart';

/// Builds with the modules the office allows the active role. It reads the
/// roles from the phone and again after every sync, so a module switched off
/// in the panel leaves Home with the next download.
class RoleModulesBuilder extends StatefulWidget {
  const RoleModulesBuilder({
    super.key,
    required this.roleKeys,
    required this.builder,
    this.loadRoles,
  });

  final Set<String> roleKeys;
  final Widget Function(BuildContext context, RoleModules modules) builder;
  final Future<List<MyRoleModel>> Function()? loadRoles;

  @override
  State<RoleModulesBuilder> createState() => _RoleModulesBuilderState();
}

class _RoleModulesBuilderState extends State<RoleModulesBuilder> {
  late final LocalQueryController<List<MyRoleModel>> _controller =
      LocalQueryController(
        widget.loadRoles ?? EerlLocalRepository.instance.getRoles,
      )..load();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) {
      final roles = _controller.data;
      return widget.builder(
        context,
        roles == null
            ? const RoleModules.all()
            : RoleModules.of(roles, widget.roleKeys),
      );
    },
  );
}
