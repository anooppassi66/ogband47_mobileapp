import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

/// Shared page shell for the auth screens: paper background, safe area,
/// keyboard-aware scrolling, `max-w-md` content column and the site's
/// `container-edge` side padding. No header menu or footer.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.child,
    this.centerVertically = true,
    this.topAction,
  });

  final Widget child;

  /// Centre the content when it is shorter than the screen (login / signup).
  final bool centerVertically;

  /// Optional control pinned to the top-right corner (e.g. a close button).
  final Widget? topAction;

  static const double _maxContentWidth = 448; // max-w-md

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= 640 ? 40.0 : 20.0; // container-edge
    final topPadding = topAction != null ? 64.0 : 40.0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyle,
      child: Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SafeArea(
            child: Stack(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final content = ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: _maxContentWidth,
                      ),
                      child: child,
                    );
                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        topPadding,
                        horizontal,
                        40,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - topPadding - 40)
                              .clamp(0, double.infinity),
                        ),
                        child: centerVertically
                            ? Center(child: content)
                            : Align(
                                alignment: Alignment.topCenter,
                                child: content,
                              ),
                      ),
                    );
                  },
                ),
                if (topAction != null)
                  Positioned(top: 8, right: 8, child: topAction!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
