import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// Shared page chrome for module detail screens (Fees, Boarding, Reports…).
///
/// Renders a gradient hero header with an accent color, back button, title,
/// optional subtitle and a custom [headerContent] area, then the [child]
/// body scrolls beneath it. Keeps every module visually consistent.
class SectionScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accent;
  final Widget child;
  final Widget? headerContent;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final bool scrollable;

  const SectionScaffold({
    super.key,
    required this.title,
    required this.icon,
    required this.accent,
    required this.child,
    this.subtitle,
    this.headerContent,
    this.actions = const [],
    this.floatingActionButton,
    this.scrollable = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: floatingActionButton,
      body: Column(
        children: [
          _Header(
            title: title,
            subtitle: subtitle,
            icon: icon,
            accent: accent,
            actions: actions,
            content: headerContent,
          ),
          Expanded(
            child: scrollable
                ? SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                    child: child,
                  )
                : child,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color accent;
  final List<Widget> actions;
  final Widget? content;

  const _Header({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.actions,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(accent, AppColors.primaryDark, 0.55)!,
            Color.lerp(accent, AppColors.primaryDark, 0.15)!,
          ],
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 12, 18),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.white),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, color: AppColors.white, size: 21),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: TextStyle(
                              color: AppColors.white.withValues(alpha: 0.8),
                              fontSize: 12.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                  ...actions,
                ],
              ),
              if (content != null) ...[
                const SizedBox(height: 16),
                content!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
