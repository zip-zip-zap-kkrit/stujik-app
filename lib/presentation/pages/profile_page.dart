import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_schedule/data/models/filter_model.dart';
import 'package:flutter_schedule/domain/filters_cubit.dart';
import 'package:flutter_schedule/settings/api_config.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = context.watch<FiltersCubit>().state.selected;

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const SizedBox(height: 8.0),
          CircleAvatar(
            radius: 36,
            backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
            child: Icon(
              Icons.person,
              size: 40,
              color: Theme.of(context).colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(height: 12.0),
          Text(
            'Гость',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4.0),
          Text(
            'Профиль и персональные настройки появятся позже',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 24.0),
          Card(
            elevation: 0,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(_iconFor(selected?.type)),
                  title: const Text('Текущий фильтр'),
                  subtitle: Text(
                    selected == null
                        ? 'Не выбран'
                        : '${FilterTypes.label(selected.type)}: ${selected.value}',
                  ),
                ),
                // const Divider(height: 1),
                // ListenableBuilder(
                //   listenable: apiConfig,
                //   builder: (context, _) {
                //     return ListTile(
                //       leading: const Icon(Icons.dns_outlined),
                //       title: const Text('Сервер'),
                //       subtitle: Text(apiConfig.baseUrl),
                //     );
                //   },
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String? type) {
    return switch (type) {
      FilterTypes.group => Icons.groups_outlined,
      FilterTypes.teacher => Icons.person_search_outlined,
      FilterTypes.room => Icons.meeting_room_outlined,
      _ => Icons.filter_alt_outlined,
    };
  }
}
