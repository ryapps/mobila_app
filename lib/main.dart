import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/app.dart';
import 'core/voice/voice_service.dart';
import 'data/datasources/local/preferences_data_source.dart';
import 'data/datasources/remote/mobila_api_client.dart';
import 'data/repositories/mobila_repository_impl.dart';
import 'domain/repositories/mobila_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final repository = MobilaRepositoryImpl(PreferencesDataSource(preferences));

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MobilaRepository>.value(value: repository),
        RepositoryProvider<VoiceService>(create: (_) => VoiceService()),
        RepositoryProvider<MobilaApiClient>(create: (_) => MobilaApiClient()),
        
      ],
      child: const MobilaApp(),
    ),
  );
}
