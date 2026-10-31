import 'package:flutter/material.dart';
import 'package:kiddo_shared/theme/tokens.generated.dart';

class ShadcnAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final List<Widget>? actions;
  final Widget? leading;

  const ShadcnAppBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.actions,
    this.leading,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: KidTokens.background,
        border: Border(bottom: BorderSide(color: KidTokens.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              if (showBack)
                leading ??
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: KidTokens.midnight,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
              if (!showBack) const SizedBox(width: KidTokens.space4),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: KidTokens.midnight,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ...?actions,
              if (actions != null) const SizedBox(width: KidTokens.space2),
            ],
          ),
        ),
      ),
    );
  }
}
