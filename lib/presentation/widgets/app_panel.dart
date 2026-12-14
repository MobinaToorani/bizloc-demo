import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Width of the results side panel on wide screens. Panels opened from it
/// (priorities, filters) cover exactly this column.
const double kSidePanelWidth = 440;
const double kWideBreakpoint = 900;

/// Opens [builder]'s content as a panel: over the results column on wide
/// screens, so the map stays visible beside it, or as a bottom sheet on
/// phones. Both use the same [AppPanelHeader], so they look alike.
Future<void> showAppPanel(
  BuildContext context, {
  required String barrierLabel,
  required WidgetBuilder builder,
}) {
  final wide = MediaQuery.sizeOf(context).width >= kWideBreakpoint;
  if (!wide) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      barrierColor: Colors.black26,
      builder: builder,
    );
  }
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: Colors.black12,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (context, _, _) {
      final scheme = Theme.of(context).colorScheme;
      return SafeArea(
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 76, 0, 12),
            child: Material(
              elevation: 2,
              shadowColor: Colors.black26,
              color: scheme.surfaceContainerLowest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(BizlocRadius.sheet),
                side: BorderSide(color: scheme.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                width: kSidePanelWidth - 24,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: builder(context),
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, -0.02),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Title row shared by panels: title, an optional text action (Reset,
/// Clear all) and a close button, all on one centered line.
class AppPanelHeader extends StatelessWidget {
  const AppPanelHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 48,
          child: Row(
            children: [
              Expanded(child: Text(title, style: text.titleLarge)),
              ?action,
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Text(
              subtitle!,
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}
