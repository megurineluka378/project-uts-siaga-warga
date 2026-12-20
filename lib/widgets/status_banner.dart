import 'package:material_ui/material_ui.dart';

enum BannerKind { info, warning, error }

class StatusBanner extends StatelessWidget {
  final String message;
  final BannerKind kind;
  const StatusBanner(this.message, {super.key, this.kind = BannerKind.info});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (kind) {
      BannerKind.info => (cs.secondaryContainer, cs.onSecondaryContainer, Icons.info_outline),
      BannerKind.warning => (const Color(0xFFFFE9B5), const Color(0xFF4A3300), Icons.warning_amber_rounded),
      BannerKind.error => (cs.errorContainer, cs.onErrorContainer, Icons.error_outline),
    };
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(message, style: TextStyle(color: fg))),
        ],
      ),
    );
  }
}
