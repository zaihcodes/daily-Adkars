import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../service_locator.dart';
import 'package:my_adkar/features/adkar/domain/entities/zekr.dart';
import 'package:my_adkar/features/adkar/presentation/bloc/zekr_detail_bloc.dart';
import 'package:my_adkar/features/adkar/presentation/bloc/progress_bloc.dart';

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

// ...existing code...
class _ZekrDetailViewState extends State<_ZekrDetailView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.zekr.description),
        centerTitle: true,
        elevation: 8,
        backgroundColor: theme.colorScheme.surface,
        shadowColor: theme.colorScheme.primary.withOpacity(0.15),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeIn,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(18),
            color: theme.colorScheme.surface,
            shadowColor: theme.colorScheme.primary.withOpacity(0.07),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: BlocBuilder<ZekrDetailBloc, ZekrDetailState>(
                builder: (context, state) {
                  final startTime = state.startTime;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeInOut,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withOpacity(
                                    0.07,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: theme.colorScheme.primary
                                          .withOpacity(0.08),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(20),
                                child: Text(
                                  widget.zekr.zekrText,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontSize: 24,
                                    height: 1.5,
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  _InfoChip(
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
                                                final minutes = elapsed
                                                    .inMinutes
                                                    .remainder(60)
                                                    .toString()
                                                    .padLeft(2, '0');
                                                final seconds = (elapsed
                                                        .inSeconds
                                                        .remainder(60))
                                                    .toString()
                                                    .padLeft(2, '0');
                                                return Text(
                                                  '$minutes:$seconds',
                                                  style:
                                                      theme
                                                          .textTheme
                                                          .titleMedium,
                                                );
                                              },
                                            )
                                            : Text(
                                              '00:00',
                                              style:
                                                  theme.textTheme.titleMedium,
                                            ),
                                    color: theme.colorScheme.primary
                                        .withOpacity(0.12),
                                  ),
                                  const SizedBox(width: 12),
                                  _InfoChip(
                                    icon: FontAwesomeIcons.checkCircle,
                                    label: Text(
                                      '${state.count}',
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    color: theme.colorScheme.primary
                                        .withOpacity(0.12),
                                  ),
                                  const Spacer(),
                                  Tooltip(
                                    message:
                                        state.timerVisible
                                            ? 'Hide Timer'
                                            : 'Show Timer',
                                    child: IconButton(
                                      icon: FaIcon(
                                        state.timerVisible
                                            ? FontAwesomeIcons.eyeSlash
                                            : FontAwesomeIcons.eye,
                                        color: theme.colorScheme.primary,
                                      ),
                                      onPressed: () {
                                        context.read<ZekrDetailBloc>().add(
                                          ToggleTimerVisibility(),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        elevation: 6,
                                        backgroundColor:
                                            theme.colorScheme.primary,
                                        foregroundColor:
                                            theme.colorScheme.onPrimary,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                      ),
                                      onPressed: () {
                                        context.read<ZekrDetailBloc>().add(
                                          IncrementCount(),
                                        );
                                      },
                                      icon: const FaIcon(FontAwesomeIcons.plus),
                                      label: const Text('Count'),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        elevation: 6,
                                        backgroundColor:
                                            theme.colorScheme.secondary,
                                        foregroundColor:
                                            theme.colorScheme.onSecondary,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                      ),
                                      onPressed: () {
                                        context.read<ZekrDetailBloc>().add(
                                          SubmitSession(widget.zekr),
                                        );
                                        context.read<ProgressBloc>().add(
                                          LoadProgress(
                                            widget.zekr.id,
                                            TimeRange.day,
                                          ),
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text('Session saved'),
                                            behavior: SnackBarBehavior.floating,
                                            backgroundColor: Colors.green,
                                          ),
                                        );
                                      },
                                      icon: const FaIcon(
                                        FontAwesomeIcons.check,
                                      ),
                                      label: const Text('Submit'),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 28),
                              Divider(color: theme.dividerColor),
                              const SizedBox(height: 10),
                              Text(
                                'Progress (Today)',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withOpacity(
                                    0.06,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: theme.colorScheme.primary
                                          .withOpacity(0.06),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.all(14),
                                child: SizedBox(
                                  height: 180,
                                  child: BlocBuilder<
                                    ProgressBloc,
                                    ProgressState
                                  >(
                                    builder: (context, pState) {
                                      if (pState.loading) {
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      }
                                      if (pState.data.isEmpty) {
                                        return const Center(
                                          child: Text('No progress yet'),
                                        );
                                      }
                                      return ListView(
                                        children:
                                            pState.data.entries
                                                .map(
                                                  (entry) => ListTile(
                                                    dense: true,
                                                    leading: const Icon(
                                                      Icons
                                                          .check_circle_outline,
                                                      color: Colors.green,
                                                    ),
                                                    title: Text(
                                                      '${entry.key}',
                                                      style:
                                                          theme
                                                              .textTheme
                                                              .bodyLarge,
                                                    ),
                                                    trailing: Text(
                                                      '${entry.value}',
                                                      style:
                                                          theme
                                                              .textTheme
                                                              .titleMedium,
                                                    ),
                                                  ),
                                                )
                                                .toList(),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A reusable info chip with icon and label for timer/count.
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final Widget label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 3,
      borderRadius: BorderRadius.circular(12),
      color: color,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FaIcon(
              icon,
              size: 16,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            label,
          ],
        ),
      ),
    );
  }
}

//
