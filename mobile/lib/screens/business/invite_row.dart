import 'package:flutter/widgets.dart';

import '../../core/field_rules.dart';
import '../../core/form_errors.dart';
import '../../models/staff.dart';
import '../../widgets/layout/form_anchors.dart';

/// Davet formunun bir kişisi. Hataları kendindedir; silinen satır hatasını da götürür.
class InviteRow {
  // Alanların backend'deki adları.
  static const nameField = 'fullName';
  static const emailField = 'email';
  static const fields = [nameField, emailField];

  final name = TextEditingController();
  final email = TextEditingController();
  final errors = FormErrors();
  final anchors = FormAnchors(fields);

  bool get hasError => fields.any((field) => errors.of(field) != null);

  /// Eski hataları siler, alanları yeniden denetler. [earlierEmails], önceki satırların
  /// e-postalarıdır; bu satırınki de eklenir.
  void check(Set<String> earlierEmails) {
    final repeated = !earlierEmails.add(FieldRules.emailKey(email.text));
    errors.replaceAll({
      nameField: ?FieldRules.name(name.text),
      emailField:
          ?FieldRules.email(email.text) ?? (repeated ? 'Bu e-posta listede iki kez var.' : null),
    });
  }

  InvitedPerson get value => (fullName: name.text.trim(), email: email.text.trim());

  void dispose() {
    name.dispose();
    email.dispose();
    errors.dispose();
  }
}
