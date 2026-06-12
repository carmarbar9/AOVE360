import 'dart:async';

import 'package:flutter/material.dart';

class AppLazyIndexedStack extends StatefulWidget {
  const AppLazyIndexedStack({
    super.key,
    required this.index,
    required this.itemCount,
    required this.itemBuilder,
    this.preload = true,
    this.preloadDelay = const Duration(milliseconds: 600),
    this.preloadInterval = const Duration(milliseconds: 180),
    this.alignment = AlignmentDirectional.topStart,
  });

  final int index;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool preload;
  final Duration preloadDelay;
  final Duration preloadInterval;
  final AlignmentGeometry alignment;

  @override
  State<AppLazyIndexedStack> createState() => _AppLazyIndexedStackState();
}

class _AppLazyIndexedStackState extends State<AppLazyIndexedStack> {
  final Set<int> _loadedIndexes = <int>{};
  Timer? _preloadTimer;

  @override
  void initState() {
    super.initState();
    _loadIndex(widget.index);
    _schedulePreload();
  }

  @override
  void didUpdateWidget(covariant AppLazyIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.itemCount != oldWidget.itemCount) {
      _loadedIndexes.removeWhere((index) => index >= widget.itemCount);
    }

    if (!_loadedIndexes.contains(widget.index)) {
      _loadIndex(widget.index);
    }

    if (widget.index != oldWidget.index ||
        widget.itemCount != oldWidget.itemCount ||
        widget.preload != oldWidget.preload) {
      _schedulePreload();
    }
  }

  @override
  void dispose() {
    _preloadTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: widget.index,
      alignment: widget.alignment,
      children: [
        for (var index = 0; index < widget.itemCount; index++)
          if (_loadedIndexes.contains(index))
            KeyedSubtree(
              key: ValueKey(index),
              child: widget.itemBuilder(context, index),
            )
          else
            const SizedBox.shrink(),
      ],
    );
  }

  void _loadIndex(int index) {
    if (index < 0 || index >= widget.itemCount) return;

    _loadedIndexes.add(index);
  }

  void _schedulePreload() {
    _preloadTimer?.cancel();

    if (!widget.preload || _loadedIndexes.length >= widget.itemCount) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _preloadTimer = Timer(widget.preloadDelay, _preloadNextIndex);
    });
  }

  void _preloadNextIndex() {
    if (!mounted || !widget.preload) return;

    final nextIndex = _nextUnloadedIndex();
    if (nextIndex == null) return;

    setState(() {
      _loadIndex(nextIndex);
    });

    if (_loadedIndexes.length < widget.itemCount) {
      _preloadTimer = Timer(widget.preloadInterval, _preloadNextIndex);
    }
  }

  int? _nextUnloadedIndex() {
    for (var offset = 1; offset < widget.itemCount; offset++) {
      final nextIndex = (widget.index + offset) % widget.itemCount;
      if (!_loadedIndexes.contains(nextIndex)) {
        return nextIndex;
      }
    }

    return null;
  }
}
