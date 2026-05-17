import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/network/secure_token_storage.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/attendance/providers/attendance_provider.dart';
import 'features/attendance/repositories/attendance_repository.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/repositories/auth_repository.dart';
import 'features/centers/providers/center_provider.dart';
import 'features/centers/repositories/center_repository.dart';
import 'features/payments/providers/payment_provider.dart';
import 'features/payments/repositories/payment_repository.dart';

/// Root widget. Composes singletons (storage, dio) once, exposes providers
/// to the rest of the tree, and binds the router to the auth state.
class TuitionApp extends StatefulWidget {
  const TuitionApp({super.key, required this.apiBaseUrl});

  final String apiBaseUrl;

  @override
  State<TuitionApp> createState() => _TuitionAppState();
}

class _TuitionAppState extends State<TuitionApp> {
  late final SecureTokenStorage _storage;
  late final AuthRepository _authRepository;
  late final AuthProvider _authProvider;
  late final ApiClient _apiClient;

  @override
  void initState() {
    super.initState();

    _storage = SecureTokenStorage();

    // We need [AuthProvider] to wire `onUnauthorized` into Dio, but the
    // provider also needs a Dio. Solve the cycle by constructing Dio first
    // with a closure that forwards to the (yet-to-be-built) provider.
    _apiClient = ApiClient(
      baseUrl: widget.apiBaseUrl,
      storage: _storage,
      onUnauthorized: () => _authProvider.handleUnauthorized(),
    );

    _authRepository = AuthRepository(
      dio: _apiClient.dio,
      storage: _storage,
    );

    _authProvider = AuthProvider(_authRepository)..bootstrap();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Infrastructure
        Provider<SecureTokenStorage>.value(value: _storage),
        Provider<ApiClient>.value(value: _apiClient),

        // Auth (already constructed - the router needs it as a listenable).
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),

        // Feature providers - lazily built off the shared Dio.
        ChangeNotifierProvider<PaymentProvider>(
          create: (_) => PaymentProvider(PaymentRepository(_apiClient.dio)),
        ),
        ChangeNotifierProvider<AttendanceProvider>(
          create: (_) =>
              AttendanceProvider(AttendanceRepository(_apiClient.dio)),
        ),
        ChangeNotifierProvider<CenterProvider>(
          create: (_) => CenterProvider(CenterRepository(_apiClient.dio)),
        ),
      ],
      child: Builder(
        builder: (context) {
          final router = AppRouter.build(context.read<AuthProvider>());
          return MaterialApp.router(
            title: 'Tuition Management',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            routerConfig: router,
          );
        },
      ),
    );
  }
}
