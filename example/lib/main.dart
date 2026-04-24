import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'screens/home_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/mail_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: AppMsgrExampleApp(),
    ),
  );
}

class AppMsgrExampleApp extends ConsumerWidget {
  const AppMsgrExampleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/mail',
          builder: (context, state) => const MailScreen(),
        ),
        GoRoute(
          path: '/chat/:channelId',
          builder: (context, state) {
            final channelId = state.pathParameters['channelId']!;
            return ChatScreen(channelId: channelId);
          },
        ),
      ],
    );

    return MaterialApp.router(
      title: 'AppMsgr SDK Example',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
