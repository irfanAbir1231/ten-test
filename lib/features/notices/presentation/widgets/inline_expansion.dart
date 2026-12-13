import 'package:flutter/widgets.dart';

/// Explicit size-factor animation avoids layout-time size mutation when a card
/// is rapidly expanded, filtered out, or relocalized in a sliver.
class InlineExpansion extends StatefulWidget {
  const InlineExpansion({
    super.key,
    required this.expanded,
    required this.duration,
    required this.builder,
  });
  final bool expanded;
  final Duration duration;
  final WidgetBuilder builder;
  @override
  State<InlineExpansion> createState() => _InlineExpansionState();
}

class _InlineExpansionState extends State<InlineExpansion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: widget.expanded ? 1 : 0,
    duration: widget.duration,
  )..addStatusListener(_onAnimationStatus);

  void _onAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && !widget.expanded) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant InlineExpansion oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;
    if (widget.expanded != oldWidget.expanded) {
      widget.expanded ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // A collapsed card has no body layout, selection state, or text measurement.
    if (!widget.expanded && _controller.isDismissed) {
      return const SizedBox.shrink();
    }
    return SizeTransition(
      sizeFactor: _controller,
      alignment: Alignment.topCenter,
      child: IgnorePointer(
        ignoring: !widget.expanded,
        child: ExcludeSemantics(
          excluding: !widget.expanded,
          child: ExcludeFocus(
            excluding: !widget.expanded,
            child: widget.builder(context),
          ),
        ),
      ),
    );
  }
}
