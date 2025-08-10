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

class _HomePageBodyState extends State<_HomePageBody> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Adkars'), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.secondary,
        child: const Icon(Icons.add),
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search Adkars',
                prefixIcon: const Icon(Icons.search),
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
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: zekrs.length,
                    itemBuilder: (context, index) {
                      final zekr = zekrs[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                        child: ListTile(
                          title: Text(
                            zekr.zekrText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          subtitle: Text(
                            zekr.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing:
                              zekr.isCustom
                                  ? IconButton(
                                    icon: const FaIcon(
                                      FontAwesomeIcons.trash,
                                      color: Colors.red,
                                    ),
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
    );
  }
}
