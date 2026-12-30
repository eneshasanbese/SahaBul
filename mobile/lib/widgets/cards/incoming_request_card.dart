import 'package:flutter/widgets.dart';

import '../buttons/secondary_button.dart';
import '../buttons/secondary_button_pair.dart';
import '../text/note_text.dart';
import 'app_card.dart';
import 'person_row.dart';

/// İlana gelen, cevap bekleyen istek. İşlevi `null` olan düğme pasiftir.
class IncomingRequestCard extends StatelessWidget {
  const IncomingRequestCard(
    this.name,
    this.description, {
    super.key,
    required this.onReject,
    required this.onAccept,
    this.note,
  });

  final String name;

  /// "Forvet · İyi için istek".
  final String description;
  final VoidCallback? onReject;
  final VoidCallback? onAccept;

  /// Neden kabul edilemediği.
  final String? note;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: AppCard.side, vertical: 11),
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        PersonRow(name, description: description),
        SecondaryButtonPair(
          SecondaryButton('Reddet', onReject),
          SecondaryButton('Kabul et', onAccept),
        ),
        if (note case final note?) NoteText(note),
      ],
    ),
  );
}
