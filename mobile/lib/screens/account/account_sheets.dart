import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/errors/app_error_text.dart';
import '../../core/field_rules.dart';
import '../../core/form_provider.dart';
import '../../providers/account_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/app_field.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/fields/phone_field.dart';
import '../../widgets/sheets/app_sheet.dart';
import '../../widgets/sheets/select_sheet.dart';
import '../../widgets/sheets/sheet_frame.dart';

Future<void> showNameSheet(BuildContext context, AccountProvider account, String fullName) =>
    showAppSheet(context, (_) => _NameSheet(account, fullName));

Future<void> showPhoneSheet(BuildContext context, AccountProvider account, String phone) =>
    showAppSheet(context, (_) => _PhoneSheet(account, phone));

Future<void> showPasswordSheet(BuildContext context, AccountProvider account) =>
    showAppSheet(context, (_) => _PasswordSheet(account));

/// Seçilen tema hemen uygulanır.
Future<void> showThemeSheet(BuildContext context) async {
  final theme = context.read<ThemeProvider>();
  final selected = await showSelectSheet(
    context,
    'Tema',
    () => [for (final mode in ThemeMode.values) SelectOption(mode, mode.label)],
    selected: theme.mode,
  );
  if (selected != null) await theme.select(selected);
}

extension ThemeModeLabel on ThemeMode {
  String get label => switch (this) {
    ThemeMode.system => 'Telefon ayarına uy',
    ThemeMode.light => 'Açık',
    ThemeMode.dark => 'Karanlık',
  };
}

/// Form pencerelerinin ortak kısmı: gönderme, hata yazısı ve kapanma.
abstract class _FormSheetState<T extends StatefulWidget> extends State<T> {
  final form = FormProvider();

  String get title;
  String get buttonLabel;
  List<Widget> buildFields();

  /// Alan adı → telefondaki kontrolün hata yazısı.
  Map<String, String?> checkFields();
  Future<void> save();

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final saved = await form.send(checkFields(), save);
    if (saved && mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: form,
    builder: (_, _) => SheetFrame(
      title,
      buildFields(),
      footer: PrimaryButton(buttonLabel, _submit, busy: form.busy),
      busy: form.busy,
      error: form.failure?.retryText,
    ),
  );
}

class _NameSheet extends StatefulWidget {
  const _NameSheet(this.account, this.fullName);

  final AccountProvider account;
  final String fullName;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends _FormSheetState<_NameSheet> {
  late final _fullName = TextEditingController(text: widget.fullName);

  @override
  String get title => 'Adı değiştir';

  @override
  String get buttonLabel => 'Kaydet';

  @override
  Map<String, String?> checkFields() => {'fullName': FieldRules.name(_fullName.text)};

  @override
  Future<void> save() => widget.account.changeName(_fullName.text);

  @override
  List<Widget> buildFields() => [
    AppField(
      'Ad soyad',
      _fullName,
      error: form.errors.of('fullName'),
      onChanged: (_) => form.errors.clear('fullName'),
    ),
  ];

  @override
  void dispose() {
    _fullName.dispose();
    super.dispose();
  }
}

class _PhoneSheet extends StatefulWidget {
  const _PhoneSheet(this.account, this.phone);

  final AccountProvider account;
  final String phone;

  @override
  State<_PhoneSheet> createState() => _PhoneSheetState();
}

class _PhoneSheetState extends _FormSheetState<_PhoneSheet> {
  late final _phone = TextEditingController()..phone = widget.phone;

  @override
  String get title => 'Telefonu değiştir';

  @override
  String get buttonLabel => 'Kaydet';

  @override
  Map<String, String?> checkFields() => {'phone': FieldRules.phone(_phone.phone)};

  @override
  Future<void> save() => widget.account.changePhone(_phone.phone);

  @override
  List<Widget> buildFields() => [
    PhoneField(
      _phone,
      error: form.errors.of('phone'),
      onChanged: (_) => form.errors.clear('phone'),
    ),
  ];

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }
}

class _PasswordSheet extends StatefulWidget {
  const _PasswordSheet(this.account);

  final AccountProvider account;

  @override
  State<_PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends _FormSheetState<_PasswordSheet> {
  final _current = TextEditingController();
  final _new = TextEditingController();

  @override
  String get title => 'Parolayı değiştir';

  @override
  String get buttonLabel => 'Parolayı değiştir';

  @override
  Map<String, String?> checkFields() => {
    'currentPassword': _current.text.isEmpty ? 'Mevcut parolanı yaz.' : null,
    'newPassword': FieldRules.newPassword(_new.text),
  };

  @override
  Future<void> save() => widget.account.changePassword(_current.text, _new.text);

  @override
  List<Widget> buildFields() => [
    PasswordField(
      'Mevcut parola',
      _current,
      error: form.errors.of('currentPassword'),
      onChanged: (_) => form.errors.clear('currentPassword'),
    ),
    PasswordField(
      'Yeni parola',
      _new,
      helper: 'En az 8 karakter, bir harf ve bir rakam',
      error: form.errors.of('newPassword'),
      onChanged: (_) => form.errors.clear('newPassword'),
    ),
  ];

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    super.dispose();
  }
}
