import 'dart:async';

import 'package:car_house_app/core/theme/app_colors.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

enum _SnackBarType { success, error, warning, info }

class AppSnackBar {
  AppSnackBar._();

  static OverlayEntry? _currentEntry;
  static GlobalKey<_ToastCardState>? _currentKey;
  static int _toastId = 0;

  static void showSuccess(BuildContext context, String message) {
    _show(context, message, _SnackBarType.success);
  }

  static void showError(BuildContext context, String message) {
    _show(context, message, _SnackBarType.error);
  }

  static void showWarning(BuildContext context, String message) {
    _show(context, message, _SnackBarType.warning);
  }

  static void showInfo(BuildContext context, String message) {
    _show(context, message, _SnackBarType.info);
  }

  static void dismissCurrent({bool immediate = false}) {
    final entry = _currentEntry;
    final key = _currentKey;
    if (immediate) {
      _currentEntry = null;
      _currentKey = null;
      if (entry != null && entry.mounted) {
        entry.remove();
      }
      return;
    }
    key?.currentState?.dismissAnimated();
  }

  static void _show(
    BuildContext context,
    String message,
    _SnackBarType type,
  ) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return;
    }

    dismissCurrent(immediate: true);

    final currentId = ++_toastId;
    final cardKey = GlobalKey<_ToastCardState>();
    late final OverlayEntry entry;

    entry = OverlayEntry(
      builder: (overlayContext) {
        final palette = AppColors.of(overlayContext);
        final textTheme = Theme.of(overlayContext).textTheme;
        final isDark = Theme.of(overlayContext).brightness == Brightness.dark;
        final mediaQuery = MediaQuery.of(overlayContext);
        final keyboardInset = mediaQuery.viewInsets.bottom;
        final bottomOffset = keyboardInset > 0
            ? keyboardInset + 16.h
            : mediaQuery.viewPadding.bottom + 114.h;

        final Color accentColor;
        final IconData icon;
        switch (type) {
          case _SnackBarType.success:
            accentColor = palette.accentAvailable;
            icon = IconsaxPlusBold.tick_circle;
          case _SnackBarType.error:
            accentColor = palette.accentDanger;
            icon = IconsaxPlusBold.close_circle;
          case _SnackBarType.warning:
            accentColor = palette.accentWarning;
            icon = IconsaxPlusBold.warning_2;
          case _SnackBarType.info:
            accentColor = palette.brandPrimary;
            icon = IconsaxPlusBold.info_circle;
        }

        return Positioned(
          left: 16.w,
          right: 16.w,
          bottom: bottomOffset,
          child: Material(
            color: AppColors.transparent,
            child: _ToastCard(
              key: cardKey,
              toastKey: ValueKey<int>(currentId),
              message: message,
              accentColor: accentColor,
              icon: icon,
              palette: palette,
              textTheme: textTheme,
              isDark: isDark,
              onRemoveEntry: () => _removeEntry(entry),
            ),
          ),
        );
      },
    );

    _currentEntry = entry;
    _currentKey = cardKey;
    overlay.insert(entry);
  }

  static void _removeEntry(OverlayEntry entry) {
    if (_currentEntry == entry) {
      _currentEntry = null;
      _currentKey = null;
    }
    if (entry.mounted) {
      entry.remove();
    }
  }
}

class _ToastCard extends StatefulWidget {
  const _ToastCard({
    super.key,
    required this.toastKey,
    required this.message,
    required this.accentColor,
    required this.icon,
    required this.palette,
    required this.textTheme,
    required this.isDark,
    required this.onRemoveEntry,
  });

  final Key toastKey;
  final String message;
  final Color accentColor;
  final IconData icon;
  final AppColorPalette palette;
  final TextTheme textTheme;
  final bool isDark;
  final VoidCallback onRemoveEntry;

  @override
  State<_ToastCard> createState() => _ToastCardState();
}

class _ToastCardState extends State<_ToastCard>
    with SingleTickerProviderStateMixin {
  final GlobalKey _cardBoxKey = GlobalKey();
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _autoDismissTimer;
  bool _routeRegistered = false;
  bool _readyForOutsideTap = false;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
      reverseDuration: const Duration(milliseconds: 200),
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    _opacity = curve;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(curve);
    _controller.forward();

    GestureBinding.instance.pointerRouter.addGlobalRoute(_handleGlobalPointer);
    _routeRegistered = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _readyForOutsideTap = true;
      }
    });

    _autoDismissTimer = Timer(const Duration(seconds: 3), dismissAnimated);
  }

  void _unregisterRoute() {
    if (_routeRegistered) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(
        _handleGlobalPointer,
      );
      _routeRegistered = false;
    }
  }

  void _handleGlobalPointer(PointerEvent event) {
    if (!_readyForOutsideTap || _isExiting || !mounted) {
      return;
    }
    if (event is! PointerDownEvent) {
      return;
    }
    final renderObject = _cardBoxKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      final local = renderObject.globalToLocal(event.position);
      if (renderObject.size.contains(local)) {
        return;
      }
    }
    dismissAnimated();
  }

  Future<void> dismissAnimated() async {
    if (_isExiting) {
      return;
    }
    _isExiting = true;
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
    _unregisterRoute();

    if (!mounted) {
      widget.onRemoveEntry();
      return;
    }

    await _controller.reverse().whenComplete(() {
      widget.onRemoveEntry();
    });
  }

  void _onSwipeDismissed() {
    if (_isExiting) {
      return;
    }
    _isExiting = true;
    _autoDismissTimer?.cancel();
    _autoDismissTimer = null;
    _unregisterRoute();
    widget.onRemoveEntry();
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _unregisterRoute();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: Dismissible(
          key: widget.toastKey,
          direction: DismissDirection.horizontal,
          onDismissed: (_) => _onSwipeDismissed(),
          child: Container(
            key: _cardBoxKey,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: widget.palette.bgSurface,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: widget.accentColor.withValues(alpha: 0.35),
                width: 1.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow.withValues(
                    alpha: widget.isDark ? 0.5 : 0.14,
                  ),
                  blurRadius: 18.r,
                  offset: Offset(0, 6.h),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 34.w,
                  height: 34.w,
                  decoration: BoxDecoration(
                    color: widget.accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Center(
                    child: Icon(
                      widget.icon,
                      size: 20.r,
                      color: widget.accentColor,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    widget.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: widget.textTheme.bodyMedium?.copyWith(
                      color: widget.palette.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
