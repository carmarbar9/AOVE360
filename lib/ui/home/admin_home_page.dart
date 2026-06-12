import 'package:aove360/ui/base/app_animated_switcher.dart';
import 'package:aove360/ui/home/home_provider.dart';
import 'package:aove360/ui/home/widgets/home_awards_tab.dart';
import 'package:aove360/ui/home/widgets/home_content_box.dart';
import 'package:aove360/ui/home/widgets/home_story_tab.dart';
import 'package:aove360/ui/home/widgets/home_tab_selector.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return RefreshIndicator(
          color: colorScheme.primary,
          notificationPredicate: (notification) => notification.depth <= 1,
          onRefresh: provider.refreshSelectedTab,
          child: CustomScrollView(
            key: const PageStorageKey<String>('admin-home-scroll'),
            controller: _scrollController,
            primary: false,
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: responsive.value(AppSpacing.xs),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const HomeContentBox(child: HomeTabSelector()),
                        SizedBox(height: responsive.value(AppSpacing.xl)),
                        Expanded(
                          child: AppAnimatedSwitcher(
                            axis: AppTransitionAxis.horizontal,
                            child: provider.selectedHomeTab == HomeTab.story
                                ? const HomeStoryTab(
                                    key: ValueKey('admin-story'),
                                    isAdminMode: true,
                                  )
                                : const HomeAwardsTab(
                                    key: ValueKey('admin-awards'),
                                    isAdminMode: true,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
