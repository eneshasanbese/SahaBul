import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_routes.dart';
import '../../models/pitch_detail.dart';
import '../../providers/new_pitch_provider.dart';
import '../../repositories/pitch_repository.dart';
import '../../services/api_client.dart';
import '../../widgets/layout/edit_guard.dart';
import '../../widgets/text/body_text.dart';
import '../../widgets/text/inner_header.dart';
import 'pitch_form.dart';

/// Ekran 19'un yeni saha hâli.
class NewPitchScreen extends StatefulWidget {
  const NewPitchScreen({super.key});

  @override
  State<NewPitchScreen> createState() => _NewPitchScreenState();
}

class _NewPitchScreenState extends State<NewPitchScreen> {
  late final NewPitchProvider _newPitch;
  final _guard = EditGuard('Yazdığın bilgiler silinir.');
  late int _addedId;

  @override
  void initState() {
    super.initState();
    _newPitch = NewPitchProvider(PitchRepository(context.read<ApiClient>()));
  }

  @override
  void dispose() {
    _guard.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => EditGuardScope(
    _guard,
    child: Scaffold(
      body: Column(
        children: [
          const InnerHeader('Saha ekle'),
          Expanded(
            child: PitchForm(
              saved: PitchInfo.initial,
              guard: _guard,
              above: const [
                BodyText(
                  'Önce bilgileri kaydet. Fotoğraf, çalışma saati ve fiyatları sonra eklersin.',
                ),
              ],
              button: 'Sahayı ekle',
              onSave: (info) async => _addedId = await _newPitch.add(info),
              onSaved: (_) => context.pushReplacement(AppRoutes.editPitch(_addedId, tab: 'hours')),
            ),
          ),
        ],
      ),
    ),
  );
}
