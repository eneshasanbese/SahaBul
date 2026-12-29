import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../states/small_spinner.dart';

/// Ekranın ana düğmesi. [busy] iken dokunulmaz, yazısının yerinde işaret döner.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
    this.label,
    this.onPressed, {
    super.key,
    this.busy = false,
    this.danger = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool busy;

  /// Onay penceresindeki tehlikeli düğme.
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      enabled: !busy,
      label: busy ? label : null,
      child: Material(
        color: danger ? colors.danger : colors.primary,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Center(
                heightFactor: 1,
                child: busy
                    ? const SmallSpinner(onPrimary: true)
                    : Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: colors.onPrimary,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
