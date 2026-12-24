import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../widgets/mascot.dart';

/// Shown over the whole app once the daily screen-time limit is reached.
class BreakScreen extends StatelessWidget {
  const BreakScreen({super.key, required this.onParentArea});

  final VoidCallback onParentArea;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: const Color(0xFF2D3A8C),
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Mascot(size: 150, mood: MascotMood.sleepy),
                        Text('🌙', style: TextStyle(fontSize: 44)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l.breakTitle,
                      textAlign: TextAlign.center,
                      style: text.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l.breakText,
                      textAlign: TextAlign.center,
                      style: text.titleMedium?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              // No tooltip: this screen sits above the Navigator, so there is
              // no Overlay to show one in.
              child: Semantics(
                label: l.parentArea,
                button: true,
                excludeSemantics: true,
                child: IconButton(
                  key: const Key('breakParentButton'),
                  color: Colors.white54,
                  icon: const Icon(Icons.lock_outline_rounded),
                  onPressed: onParentArea,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
