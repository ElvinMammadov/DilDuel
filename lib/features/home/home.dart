import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dic/core/ads/banner_ad_slot.dart';
import 'package:flutter_dic/core/analytics/analytics_service.dart';
import 'package:flutter_dic/core/di/dependency_injection.dart';
import 'package:flutter_dic/core/state/ads_cubit.dart';
import 'package:flutter_dic/core/state/ads_state.dart';
import 'package:flutter_dic/core/theme/app_colors.dart';
import 'package:flutter_dic/core/theme/app_text_styles.dart';
import 'package:flutter_dic/core/utils/dimensions.dart';
import 'package:flutter_dic/features/auth/auth.dart';
import 'package:flutter_dic/features/home/widgets/guest_data_dialog.dart';
import 'package:flutter_dic/features/widgets/app_bar.dart';
import 'package:flutter_dic/features/search/search.dart';
import 'package:flutter_dic/features/quiz/quiz.dart';
import 'package:flutter_dic/features/training/training.dart';
import 'package:flutter_dic/features/bookmarks/bookmarks.dart';
import 'package:easy_localization/easy_localization.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const <Widget>[
    SearchScreen(),
    TrainingScreen(),
    QuizScreen(),
    BookmarksScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // The consent form needs a visible screen to present on.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(context.read<AdsCubit>().init());
      unawaited(
        sl<AnalyticsService>().setUserProperty(
          AnalyticsUserProperties.appLanguage,
          context.locale.languageCode,
        ),
      );
    });
  }

  /// Search always shows the banner; the other tabs show it only inside a
  /// practice screen, not on their card lists.
  bool _bannerAllowed(AdsState ads) => switch (_currentIndex) {
        1 => ads.trainingSessionActive,
        2 => ads.quizSectionOpen,
        3 => ads.bookmarksSectionOpen,
        _ => true,
      };

  void _onTabTapped(int index) {
    if (index == _currentIndex) return;

    // Refresh bookmarks when switching to the Bookmarks tab
    if (index == 3) {
      context.read<BookmarksBloc>().loadBookmarks();
    }

    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
        listeners: <BlocListenerBase<dynamic, dynamic>>[
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (AuthState p, AuthState c) =>
                c is AuthGuestDataDecision && p is! AuthGuestDataDecision,
            listener: (BuildContext ctx, AuthState state) =>
                GuestDataDialog.show(ctx, ctx.read<AuthCubit>()),
          ),
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (AuthState p, AuthState c) =>
                p is AuthAuthenticated && c is AuthUnauthenticated,
            listener: (BuildContext ctx, AuthState state) =>
                ctx.read<BookmarksBloc>().reset(),
          ),
          // Sign-in replaces the saved words in the database; reload them in
          // case the Bookmarks tab is already open (it only reloads when
          // switched to).
          BlocListener<AuthCubit, AuthState>(
            listenWhen: (AuthState p, AuthState c) =>
                p is! AuthAuthenticated && c is AuthAuthenticated,
            listener: (BuildContext ctx, AuthState state) =>
                ctx.read<BookmarksBloc>().loadBookmarks(),
          ),
        ],
        child: Scaffold(
          appBar: DilDuelAppBar(
            title: 'app.title'.tr(),
            showBackButton: false,
            showDictionarySwitcher: _currentIndex == 0 || _currentIndex == 2,
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: _pages,
          ),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              BlocBuilder<AdsCubit, AdsState>(
                builder: (BuildContext context, AdsState ads) {
                  if (!ads.canRequestAds) return const SizedBox.shrink();
                  return BannerAdSlot(visible: _bannerAllowed(ads));
                },
              ),
              _DesignedNavBar(
                currentIndex: _currentIndex,
                onTap: _onTabTapped,
              ),
            ],
          ),
        ),
      );
}

class _DesignedNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _DesignedNavBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = AppColors.of(context);
    final Color primary = colors.primary;
    final Color primaryTint = colors.primaryTint;
    final Color textSecondary = colors.textSecondary;
    final Color surface = colors.surface;
    final Color border = colors.border;

    final List<({IconData icon, String label})> items =
        <({IconData icon, String label})>[
      (icon: Icons.search, label: 'app.search'.tr()),
      (icon: Icons.draw_outlined, label: 'app.training'.tr()),
      (icon: Icons.school_outlined, label: 'app.quiz'.tr()),
      (icon: Icons.favorite_border, label: 'app.bookmarks'.tr()),
    ];

    return Container(
      decoration: BoxDecoration(
        color: surface,
        border: Border(top: BorderSide(color: border)),
      ),
      padding: EdgeInsets.only(
        top: Dimensions.padding8,
        // Clear the system navigation bar: 3-button mode is taller than the
        // gesture bar, and Android 15+ draws the app behind it.
        bottom: math.max(
          Dimensions.padding20,
          MediaQuery.viewPaddingOf(context).bottom,
        ),
        left: Dimensions.padding6,
        right: Dimensions.padding6,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List<Widget>.generate(items.length, (int i) {
          final bool active = i == currentIndex;
          return GestureDetector(
            onTap: () => onTap(i),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.padding14,
                vertical: Dimensions.padding6,
              ),
              decoration: BoxDecoration(
                color: active ? primaryTint : Colors.transparent,
                borderRadius: BorderRadius.circular(Dimensions.borderRadius),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(
                    active ? _filledIcon(items[i].icon) : items[i].icon,
                    size: Dimensions.itemHeight20,
                    color: active ? primary : textSecondary,
                  ),
                  const SizedBox(height: Dimensions.padding3),
                  Text(
                    items[i].label,
                    style: AppTextStyles.labelSmall(
                        active ? primary : textSecondary),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  IconData _filledIcon(IconData outline) {
    final Map<IconData, IconData> map = <IconData, IconData>{
      Icons.search: Icons.search,
      Icons.favorite_border: Icons.favorite,
      Icons.school_outlined: Icons.school,
      Icons.draw_outlined: Icons.draw,
    };
    return map[outline] ?? outline;
  }
}
