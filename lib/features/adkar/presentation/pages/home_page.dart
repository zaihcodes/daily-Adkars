import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../service_locator.dart';
import 'package:my_adkar/features/adkar/domain/entities/zekr.dart';
import '../bloc/zekr_list_bloc.dart';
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

// ...existing code...
class _HomePageBodyState extends State<_HomePageBody>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  late CurvedAnimation _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Daily Adkars'),
        centerTitle: true,
        elevation: 8,
        shadowColor: theme.colorScheme.primary.withOpacity(0.2),
        backgroundColor: theme.colorScheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: theme.colorScheme.primary,
        icon: const Icon(Icons.add, size: 28),
        label: const Text('Add Zekr'),
        elevation: 8,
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
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(16),
                shadowColor: theme.colorScheme.primary.withOpacity(0.08),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search Adkars',
                    prefixIcon: const Icon(Icons.search, size: 26),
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
                    filled: true,
                    fillColor: theme.colorScheme.surface,
                    contentPadding: const EdgeInsets.symmetric(vertical: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  style: theme.textTheme.bodyLarge,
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
            Expanded(
              child: BlocBuilder<ZekrListBloc, ZekrListState>(
                builder: (context, state) {
                  if (state is ZekrListLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is ZekrListError) {
                    return Center(child: Text(state.message));
                  }
                  if (state is ZekrListLoaded) {
                    final zekrs = state.zekrs;
                    if (zekrs.isEmpty) {
                      return const Center(child: Text('No Adkars found.'));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      itemCount: zekrs.length,
                      itemBuilder: (context, index) {
                        final zekr = zekrs[index];
                        return TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: 1),
                          duration: Duration(milliseconds: 350 + index * 60),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.translate(
                                offset: Offset(0, (1 - value) * 30),
                                child: child,
                              ),
                            );
                          },
                          child: Card(
                            margin: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            elevation: 10,
                            shadowColor: theme.colorScheme.primary.withOpacity(
                              0.12,
                            ),
                            color: theme.colorScheme.surface,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 14,
                              ),
                              title: Text(
                                zekr.zekrText,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6.0),
                                child: Text(
                                  zekr.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withOpacity(0.7),
                                  ),
                                ),
                              ),
                              trailing:
                                  zekr.isCustom
                                      ? IconButton(
                                        icon: const FaIcon(
                                          FontAwesomeIcons.trash,
                                          color: Colors.redAccent,
                                          size: 22,
                                        ),
                                        tooltip: 'Delete',
                                        onPressed: () {
                                          context.read<ZekrListBloc>().add(
                                            DeleteZekrEvent(zekr.id),
                                          );
                                        },
                                      )
                                      : null,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ZekrDetailPage(zekr: zekr),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
