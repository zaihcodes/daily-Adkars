import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../service_locator.dart';
import 'package:my_adkar/features/adkar/domain/entities/zekr.dart';
import 'package:my_adkar/features/adkar/presentation/bloc/zekr_detail/zekr_detail_bloc.dart';
import 'package:my_adkar/features/adkar/presentation/bloc/progress/progress_bloc.dart';

/// Detail page for a single Zekr where the user can read, count and submit.
class ZekrDetailPage extends StatelessWidget {
  final Zekr zekr;

  const ZekrDetailPage({super.key, required this.zekr});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<ZekrDetailBloc>()..add(StartSession(zekr)),
        ),
        BlocProvider(
          create:
              (_) =>
                  getIt<ProgressBloc>()
                    ..add(LoadProgress(zekr.id, TimeRange.day)),
        ),
      ],
      child: _ZekrDetailView(zekr: zekr),
    );
  }
}

class _ZekrDetailView extends StatefulWidget {
  final Zekr zekr;
  const _ZekrDetailView({super.key, required this.zekr});

  @override
  State<_ZekrDetailView> createState() => _ZekrDetailViewState();
}

class _ZekrDetailViewState extends State<_ZekrDetailView>
    with SingleTickerProviderStateMixin {
  bool _showReward = false;
  Timer? _rewardTimer;
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _rewardTimer?.cancel();
    super.dispose();
  }

  void _incrementCount() {
    context.read<ZekrDetailBloc>().add(IncrementCount());
    _animationController.forward(from: 0.0);
  }

  void _submitSession() {
    context.read<ZekrDetailBloc>().add(SubmitSession(widget.zekr));
    context.read<ProgressBloc>().add(
      LoadProgress(widget.zekr.id, TimeRange.day),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Session saved')));
    setState(() {
      _showReward = true;
    });
    _rewardTimer?.cancel();
    _rewardTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _showReward = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'Zekr Detail',
          style: GoogleFonts.amiri(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: theme.colorScheme.primary,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Subtle background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  theme.scaffoldBackgroundColor,
                  theme.scaffoldBackgroundColor.withOpacity(0.8),
                ],
              ),
            ),
          ),
          BlocBuilder<ZekrDetailBloc, ZekrDetailState>(
            builder: (context, state) {
              final startTime = state.startTime;
              return CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 80, 16, 16),
                      child: Column(
                        children: [
                          SizedBox(height: 20),
                          Hero(
                            tag: 'zekr_card_${widget.zekr.id}',
                            child: Material(
                              elevation: 4,
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: LinearGradient(
                                    colors: [
                                      theme.cardColor,
                                      theme.cardColor.withOpacity(0.7),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: Text(
                                  widget.zekr.zekrText,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.amiri(
                                    fontSize: 24,
                                    height: 1.6,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            title: Text(
                              widget.zekr.description.length > 30
                                  ? '${widget.zekr.description.substring(0, 30)}...'
                                  : widget.zekr.description,
                              textDirection: TextDirection.rtl,
                              style: GoogleFonts.amiri(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.grey[700],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                10.0,
                              ), // Adjust radius as needed
                              side: BorderSide(
                                color:
                                    theme.colorScheme.secondary, // Border color
                                width: 0.5, // Border width
                              ),
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                ),
                                child: Text(
                                  widget.zekr.description,
                                  style: GoogleFonts.amiri(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildInfoChip(
                            icon: FontAwesomeIcons.clock,
                            label:
                                state.timerVisible && startTime != null
                                    ? StreamBuilder<int>(
                                      stream: Stream<int>.periodic(
                                        const Duration(seconds: 1),
                                        (x) => x,
                                      ),
                                      builder: (context, snapshot) {
                                        final elapsed = DateTime.now()
                                            .difference(startTime);
                                        final minutes = elapsed.inMinutes
                                            .remainder(60)
                                            .toString()
                                            .padLeft(2, '0');
                                        final seconds = elapsed.inSeconds
                                            .remainder(60)
                                            .toString()
                                            .padLeft(2, '0');
                                        return Text(
                                          '$minutes:$seconds',
                                          style: GoogleFonts.amiri(
                                            fontSize: 16,
                                          ),
                                        );
                                      },
                                    )
                                    : Text(
                                      '00:00',
                                      style: GoogleFonts.amiri(fontSize: 16),
                                    ),
                          ),
                          IconButton(
                            icon: FaIcon(
                              state.timerVisible
                                  ? FontAwesomeIcons.eyeSlash
                                  : FontAwesomeIcons.eye,
                            ),
                            onPressed: () {
                              context.read<ZekrDetailBloc>().add(
                                ToggleTimerVisibility(),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Center(
                        child: GestureDetector(
                          onTap: _incrementCount,
                          child: ScaleTransition(
                            scale: _pulseAnimation,
                            child: Container(
                              width: 180,
                              height: 180,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: theme.colorScheme.primary,
                                boxShadow: [
                                  BoxShadow(
                                    color: theme.colorScheme.primary
                                        .withOpacity(0.4),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${state.count}',
                                    style: GoogleFonts.amiri(
                                      fontSize: 48,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Tap to Count',
                                    style: GoogleFonts.amiri(
                                      fontSize: 14,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ElevatedButton.icon(
                        onPressed: _submitSession,
                        icon: const FaIcon(FontAwesomeIcons.check),
                        label: Text(
                          'Submit Session',
                          style: GoogleFonts.amiri(fontSize: 16),
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          backgroundColor: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 32, 16, 8),
                      child: Text(
                        'Today\'s Progress',
                        style: GoogleFonts.amiri(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: BlocBuilder<ProgressBloc, ProgressState>(
                      builder: (context, pState) {
                        if (pState.loading) {
                          return const SliverToBoxAdapter(
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        if (pState.data.isEmpty) {
                          return const SliverToBoxAdapter(
                            child: Center(child: Text('No progress yet')),
                          );
                        }
                        return SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final entry = pState.data.entries.toList()[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
                                ),
                                title: Text(
                                  entry.key.toString(),
                                  style: GoogleFonts.amiri(fontSize: 16),
                                ),
                                trailing: Text(
                                  '${entry.value}',
                                  style: GoogleFonts.amiri(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }, childCount: pState.data.length),
                        );
                      },
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              );
            },
          ),
          // Enhanced reward animation
          if (_showReward)
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: AnimatedOpacity(
                    opacity: _showReward ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 500),
                    child: AnimatedScale(
                      scale: _showReward ? 1.5 : 0.5,
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.elasticOut,
                      child: Icon(
                        Icons.star_rate_rounded,
                        size: 120,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required Widget label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [FaIcon(icon, size: 18), const SizedBox(width: 12), label],
      ),
    );
  }
}
