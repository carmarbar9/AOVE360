import 'package:aove360/utils/responsive.dart';
import 'package:flutter/material.dart';

class HomeContentBox extends StatelessWidget {
  const HomeContentBox({
    super.key,
    required this.child,
    this.expandHeight = false,
  });

  final Widget child;
  final bool expandHeight;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: responsive.pagePadding),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive.contentMaxWidth(360),
          ),
          child: expandHeight ? SizedBox.expand(child: child) : child,
        ),
      ),
    );
  }
}
