import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import '../core/theme.dart';

/// Custom Windows title bar: logo + title, drag area,
/// minimize / maximize / close buttons.
class WindowTitleBar extends StatelessWidget {
  const WindowTitleBar({super.key});

  Future<void> _toggleMaximize() async {
    if (await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    } else {
      await windowManager.maximize();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onPanStart: (_) => windowManager.startDragging(),
              onDoubleTap: _toggleMaximize,
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset('assets/icon/app_icon.png', width: 16, height: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Simple Do',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: context.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          _WindowButton(Icons.remove, windowManager.minimize),
          _WindowButton(Icons.crop_square, _toggleMaximize, size: 13),
          _WindowButton(Icons.close, windowManager.close),
        ],
      ),
    );
  }
}

class _WindowButton extends StatelessWidget {
  const _WindowButton(this.icon, this.onPressed, {this.size = 14});

  final IconData icon;
  final VoidCallback onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: size, color: context.mutedColor),
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 40, height: 34),
    );
  }
}