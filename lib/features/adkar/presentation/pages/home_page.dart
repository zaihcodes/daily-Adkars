import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart'; // Added for elegant fonts

import '../../../../theme_cubit.dart';
import '../../../../service_locator.dart';
import 'package:my_adkar/features/adkar/domain/repositories/progress_repository.dart';
import 'package:my_adkar/features/adkar/domain/entities/zekr.dart';
import '../bloc/zekr_list/zekr_list_bloc.dart';
import 'zekr_detail_page.dart';
import 'add_zekr_page.dart';

/// Home page displaying all Adkars and allowing search, addition and deletion.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ZekrListBloc>()..add(LoadZekrs()),
      child: const _HomePageBody(),
    );
  }
}

class _HomePageBody extends StatefulWidget {
  const _HomePageBody({super.key});

  @override
  State<_HomePageBody> createState() => _HomePageBodyState();
}

class _HomePageBodyState extends State<_HomePageBody> {
  final TextEditingController _searchController = TextEditingController();

  /// Calculates the total Zikr counts submitted today across all Zikr.
  Future<int> _calculateTodayTotal() async {
    final progressRepo = getIt<ProgressRepository>();
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final logs = await progressRepo.getLogsInRange(start, now);
    return logs.fold<int>(0, (sum, log) => sum + log.count);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true, // For transparent app bar effect
      appBar: AppBar(
        title: Text(
          'Daily Adkars',
          style: GoogleFonts.amiri(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.palette),
            onPressed: () {
              // Toggle between calm and gaming themes.
              context.read<ThemeCubit>().toggleTheme();
            },
            tooltip: 'Switch Theme',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: theme.colorScheme.secondary,
        icon: const Icon(Icons.add),
        label: Text('Add Zekr', style: GoogleFonts.amiri()),
        onPressed: () async {
          final result = await Navigator.push<Zekr?>(
            context,
            MaterialPageRoute(builder: (_) => const AddZekrPage()),
          );
          if (result != null) {
            context.read<ZekrListBloc>().add(AddZekrEvent(result));
          }
        },
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(), // Smooth, addictive scrolling
        slivers: [
          // Collapsible header with parallax effect
          SliverAppBar(
            expandedHeight: 300.0,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: EdgeInsets.zero,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Parallax background image
                  // ParallaxImage(
                  //   image: const AssetImage('assets/home_header.png'),
                  //   extent: 300.0,
                  // ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.black.withOpacity(0.1),
                        ],
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'السلام عليكم',
                          style: GoogleFonts.amiri(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Embark on your daily journey of remembrance',
                          style: GoogleFonts.amiri(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FutureBuilder<int>(
                          future: _calculateTodayTotal(),
                          builder: (context, snapshot) {
                            final total = snapshot.data ?? 0;
                            final xp = total;
                            final level = (xp ~/ 100) + 1;
                            final progress = (xp % 100) / 100.0;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Level $level',
                                      style: GoogleFonts.amiri(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.star,
                                      color: theme.colorScheme.secondary,
                                      size: 20,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 8,
                                    backgroundColor: Colors.white.withOpacity(
                                      0.3,
                                    ),
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      theme.colorScheme.secondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '$xp XP today',
                                  style: GoogleFonts.amiri(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Pinned search bar with elegant design
          SliverPersistentHeader(
            pinned: true,
            delegate: _SearchHeaderDelegate(
              minExtent: 80.0,
              maxExtent: 80.0,
              child: Container(
                color: theme.scaffoldBackgroundColor.withOpacity(0.95),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search Adkars...',
                    hintStyle: GoogleFonts.amiri(color: Colors.grey),
                    prefixIcon: Icon(
                      Icons.search,
                      color: theme.colorScheme.secondary,
                    ),
                    suffixIcon:
                        _searchController.text.isNotEmpty
                            ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                context.read<ZekrListBloc>().add(LoadZekrs());
                                setState(() {});
                              },
                            )
                            : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: theme.cardColor,
                  ),
                  onChanged: (value) {
                    setState(() {});
                    if (value.isEmpty) {
                      context.read<ZekrListBloc>().add(LoadZekrs());
                    } else {
                      context.read<ZekrListBloc>().add(SearchZekrs(value));
                    }
                  },
                ),
              ),
            ),
          ),
          // The list of Zekrs with enhanced animations and card designs
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: BlocBuilder<ZekrListBloc, ZekrListState>(
              builder: (context, state) {
                if (state is ZekrListLoading) {
                  return const SliverToBoxAdapter(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (state is ZekrListError) {
                  return SliverToBoxAdapter(
                    child: Center(child: Text(state.message)),
                  );
                }
                if (state is ZekrListLoaded) {
                  final zekrs = state.zekrs;
                  if (zekrs.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Center(child: Text('No Adkars found.')),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final zekr = zekrs[index];
                      // Staggered delay for addictive reveal
                      final delay = Duration(
                        milliseconds: 100 * index.clamp(0, 5),
                      );
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(0, 50 * (1 - value)),
                            child: Opacity(opacity: value, child: child),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                PageRouteBuilder(
                                  transitionDuration: const Duration(
                                    milliseconds: 800,
                                  ),
                                  pageBuilder:
                                      (_, animation, secondaryAnimation) =>
                                          ScaleTransition(
                                            scale: animation,
                                            child: ZekrDetailPage(zekr: zekr),
                                          ),
                                ),
                              );
                            },
                            child: Hero(
                              tag: 'zekr_card_${zekr.id}',
                              child: Material(
                                elevation: 4,
                                borderRadius: BorderRadius.circular(20),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: LinearGradient(
                                      colors: [
                                        theme.cardColor,
                                        theme.cardColor.withOpacity(0.8),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(16),
                                    title: Text(
                                      zekr.zekrText,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.amiri(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        zekr.description,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.amiri(
                                          fontSize: 14,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (zekr.isCustom)
                                          IconButton(
                                            icon: const FaIcon(
                                              FontAwesomeIcons.trash,
                                              color: Colors.red,
                                            ),
                                            onPressed: () {
                                              context.read<ZekrListBloc>().add(
                                                DeleteZekrEvent(zekr.id),
                                              );
                                            },
                                          ),
                                        Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                          color: theme.colorScheme.secondary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }, childCount: zekrs.length),
                  );
                }
                return const SliverToBoxAdapter(child: SizedBox.shrink());
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Custom widget for parallax effect in SliverAppBar
class ParallaxImage extends StatelessWidget {
  final AssetImage image;
  final double extent;

  const ParallaxImage({super.key, required this.image, required this.extent});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double parallax = (extent - constraints.maxHeight) / extent;
        return OverflowBox(
          alignment: Alignment(0, -1 + parallax),
          minHeight: constraints.maxHeight,
          maxHeight: double.infinity,
          child: Image(image: image, fit: BoxFit.cover, height: extent),
        );
      },
    );
  }
}

// Delegate for persistent search header
class _SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  @override
  final double minExtent;
  @override
  final double maxExtent;
  final Widget child;

  _SearchHeaderDelegate({
    required this.minExtent,
    required this.maxExtent,
    required this.child,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) =>
      false;
}
