import 'package:erp_flutter/core/config/app_config.dart';
import 'package:erp_flutter/core/theme/app_theme.dart';
import 'package:erp_flutter/data/repositories/auth_repository.dart';
import 'package:erp_flutter/data/repositories/expense_repository.dart';
import 'package:erp_flutter/data/repositories/product_repository.dart';
import 'package:erp_flutter/data/services/api_client.dart';
import 'package:erp_flutter/presentation/auth/auth_controller.dart';
import 'package:erp_flutter/presentation/auth/auth_page.dart';
import 'package:erp_flutter/presentation/dashboard/dashboard_shell.dart';
import 'package:erp_flutter/presentation/expenses/expense_controller.dart';
import 'package:erp_flutter/presentation/products/product_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

class ErpApp extends StatelessWidget {
  const ErpApp({super.key, required this.isFirebaseReady});

  final bool isFirebaseReady;

  @override
  Widget build(BuildContext context) {
    const secureStorage = FlutterSecureStorage();
    final apiClient = ApiClient(
      baseUrl: AppConfig.backendBaseUrl,
      tokenProvider: () => secureStorage.read(key: 'jwt_token'),
    );
    final authRepo = AuthRepository(
      apiClient: apiClient,
      secureStorage: secureStorage,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthController(authRepo)
            ..setFirebaseReady(isFirebaseReady)
            ..tryRestoreSession(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ProductController(ProductRepository(apiClient: apiClient)),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ExpenseController(ExpenseRepository(apiClient: apiClient)),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppConfig.appName,
        theme: AppTheme.light(),
        home: Consumer<AuthController>(
          builder: (context, auth, _) {
            if (auth.isInitializing) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return auth.isAuthenticated
                ? const DashboardShell()
                : const AuthPage();
          },
        ),
      ),
    );
  }
}
