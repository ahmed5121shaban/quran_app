import 'package:flutter/material.dart';

class GlassMenu extends StatelessWidget {
  final List<GlassMenuItem> items;

  const GlassMenu({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ColorFilter.mode(
          Colors.black.withValues(alpha: 0.3),
          BlendMode.srcOver,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: items.map((item) {
              return _GlassMenuItemWidget(item: item);
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _GlassMenuItemWidget extends StatelessWidget {
  final GlassMenuItem item;

  const _GlassMenuItemWidget({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: item.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, color: item.isActive ? const Color(0xFFE2B714) : Colors.white70, size: 24),
              if (item.label != null) ...[
                const SizedBox(height: 4),
                Text(
                  item.label!,
                  style: TextStyle(
                    color: item.isActive ? const Color(0xFFE2B714) : Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class GlassMenuItem {
  final IconData icon;
  final String? label;
  final VoidCallback onTap;
  final bool isActive;

  GlassMenuItem({
    required this.icon,
    this.label,
    required this.onTap,
    this.isActive = false,
  });
}

class GlassFloatingMenu extends StatefulWidget {
  final List<GlassMenuItem> items;
  final Widget child;

  const GlassFloatingMenu({
    super.key,
    required this.items,
    required this.child,
  });

  @override
  State<GlassFloatingMenu> createState() => _GlassFloatingMenuState();
}

class _GlassFloatingMenuState extends State<GlassFloatingMenu>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutBack,
    );
    _opacityAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Positioned(
          left: 20,
          bottom: 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isExpanded)
                SizeTransition(
                  sizeFactor: _scaleAnimation,
                  alignment: Alignment.centerRight,
                  child: FadeTransition(
                    opacity: _opacityAnimation,
                    child: GlassMenu(items: widget.items),
                  ),
                ),
              const SizedBox(height: 12),
              FloatingActionButton(
                onPressed: _toggle,
                backgroundColor: Colors.white.withValues(alpha: 0.15),
                elevation: 0,
                child: BackdropFilter(
                  filter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.2),
                    BlendMode.srcOver,
                  ),
                  child: Icon(
                    _isExpanded ? Icons.close : Icons.menu,
                    color: const Color(0xFFE2B714),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
