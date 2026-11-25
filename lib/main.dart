import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_schedule/core/database/hive_init.dart';
import 'package:flutter_schedule/data/datasources/api_client.dart';
import 'package:flutter_schedule/data/repository/filters_repo.dart';
import 'package:flutter_schedule/data/repository/lessons_repo.dart';
import 'package:flutter_schedule/data/repository/notes_repo.dart';
import 'package:flutter_schedule/domain/filters_cubit.dart';
import 'package:flutter_schedule/domain/lessons_cubit.dart';
import 'package:flutter_schedule/domain/notes_cubit.dart';
import 'package:flutter_schedule/presentation/navigation/app_router.dart';
import 'package:flutter_schedule/settings/api_config.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/theme/app_theme.dart';
import 'package:screen_size_adapter/screen_size_adapter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('ru_RU');
  await apiConfig.load();
  await initHive();

  final api = ApiClient();

  runApp(
    MyApp(
      lessonsRepo: LessonsRepo(api: api),
      filtersRepo: FiltersRepository(api),
      notesRepo: NotesRepo(),
    ),
  );
}

class MyApp extends StatefulWidget {
  final LessonsRepo lessonsRepo;
  final FiltersRepository filtersRepo;
  final NotesRepo notesRepo;

  const MyApp({
    super.key,
    required this.lessonsRepo,
    required this.filtersRepo,
    required this.notesRepo,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => LessonsCubit(widget.lessonsRepo)),
        BlocProvider(create: (_) => FiltersCubit(widget.filtersRepo)),
        BlocProvider(create: (_) => NotesCubit(widget.notesRepo)),
      ],
      child: ScreenSizeAdapter(
        config: ScreenSizeAdapterConfig(designSize: Size(412, 917)),
        child: MaterialApp.router(
          title: 'Расписание',
          routerConfig: _router,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
