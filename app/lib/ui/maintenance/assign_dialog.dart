import 'package:material_ui/material_ui.dart';
import 'package:pms/data/local/app_database.dart';
import 'package:pms/l10n/generated/app_localizations.dart';
import 'package:pms/ui/core/ui/choice_chips_field.dart';

/// Who fixes a repair: a member (their user ID and name), or a worker from
/// outside (no ID), named here with an optional phone number.
typedef RepairAssignee = ({String? memberId, String name, String phone});

/// Asks who fixes a repair. Null when cancelled.
Future<RepairAssignee?> askRepairAssignee(
  BuildContext context,
  List<LocalMembership> members,
) => showDialog<RepairAssignee>(
  context: context,
  builder: (_) => _AssignDialog(members: members),
);

class _AssignDialog extends StatefulWidget {
  const new({required this.members});

  final List<LocalMembership> members;

  @override
  State<_AssignDialog> createState() => _AssignDialogState();
}

class _AssignDialogState extends State<_AssignDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  late bool _outside = widget.members.isEmpty;
  String? _memberId;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  /// "Jean Mugabo (Staff)".
  String _memberLabel(AppLocalizations texts, LocalMembership member) {
    final role = switch (member.role) {
      'owner' => texts.roleOwner,
      'manager' => texts.roleManager,
      _ => texts.roleStaff,
    };
    return '${member.fullName} ($role)';
  }

  void _assign() {
    if (!_form.currentState!.validate()) return;
    final member = widget.members
        .where((member) => member.userId == _memberId)
        .firstOrNull;
    Navigator.of(context).pop((
      memberId: _outside ? null : _memberId,
      name: _outside ? _name.text.trim() : member!.fullName,
      phone: _outside ? _phone.text.trim() : '',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(texts.repairAssignTitle),
      scrollable: true,
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.members.isNotEmpty)
              ChoiceChipsField<bool>(
                label: texts.repairAssignedTo,
                options: [
                  ChipOption(
                    value: false,
                    label: texts.repairAssignMember,
                    icon: Icons.badge_outlined,
                  ),
                  ChipOption(
                    value: true,
                    label: texts.repairAssignWorker,
                    icon: Icons.handyman_outlined,
                  ),
                ],
                selected: _outside,
                onSelected: (outside) => setState(() => _outside = outside),
              ),
            if (!_outside)
              DropdownButtonFormField<String>(
                initialValue: _memberId,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: texts.repairAssignMember,
                ),
                items: [
                  for (final member in widget.members)
                    DropdownMenuItem(
                      value: member.userId,
                      child: Text(_memberLabel(texts, member)),
                    ),
                ],
                onChanged: (id) => setState(() => _memberId = id),
                validator: (id) => id == null ? texts.repairChooseMember : null,
              )
            else ...[
              TextFormField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: texts.repairWorkerName),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? texts.repairWorkerNameNeeded
                    : null,
              ),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: texts.repairWorkerPhoneOptional,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(texts.cancel),
        ),
        FilledButton(onPressed: _assign, child: Text(texts.repairActionAssign)),
      ],
    );
  }
}
