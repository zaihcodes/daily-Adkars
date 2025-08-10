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

class _ZekrDetailViewState extends State<_ZekrDetailView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.zekr.description), centerTitle: true),
      body: BlocBuilder<ZekrDetailBloc, ZekrDetailState>(
        builder: (context, state) {
          final startTime = state.startTime;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            widget.zekr.zekrText,
                            style: Theme.of(context).textTheme.titleLarge!
                                .copyWith(fontSize: 22, height: 1.5),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const FaIcon(
                                    FontAwesomeIcons.clock,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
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
                                          final seconds = (elapsed.inSeconds
                                              .remainder(
                                                60,
                                              )).toString().padLeft(2, '0');
                                          return Text('$minutes:$seconds');
                                        },
                                      )
                                      : const Text('00:00'),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const FaIcon(
                                    FontAwesomeIcons.checkCircle,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text('${state.count}'),
                                ],
                              ),
                            ),
                            const Spacer(),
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
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  context.read<ZekrDetailBloc>().add(
                                    IncrementCount(),
                                  );
                                },
                                icon: const FaIcon(FontAwesomeIcons.plus),
                                label: const Text('Count'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  context.read<ZekrDetailBloc>().add(
                                    SubmitSession(widget.zekr),
                                  );
                                  context.read<ProgressBloc>().add(
                                    LoadProgress(widget.zekr.id, TimeRange.day),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Session saved'),
                                    ),
                                  );
                                },
                                icon: const FaIcon(FontAwesomeIcons.check),
                                label: const Text('Submit'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Divider(color: Colors.grey.shade400),
                        const SizedBox(height: 8),
                        Text(
                          'Progress (Today)',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: SizedBox(
                            height: 200,
                            child: BlocBuilder<ProgressBloc, ProgressState>(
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
                                              title: Text('${entry.key}'),
                                              trailing: Text('${entry.value}'),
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
            ),
          );
        },
      ),
    );
  }
}
