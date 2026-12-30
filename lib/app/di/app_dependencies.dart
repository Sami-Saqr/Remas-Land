/// Application-wide dependency injection tree providing Drift DAOs,
/// repositories, sync services, and root BLoCs/Cubits.
///
/// Register new shared repositories and global BLoCs here.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remas_land/app/theme/app_settings_cubit.dart';
import 'package:remas_land/core/database/app_database.dart';
import 'package:remas_land/core/database/daos/account_dao.dart';
import 'package:remas_land/core/database/daos/cart_dao.dart';
import 'package:remas_land/core/database/daos/catalog_dao.dart';
import 'package:remas_land/core/database/daos/orders_dao.dart';
import 'package:remas_land/core/database/daos/wallet_dao.dart';
import 'package:remas_land/core/storage/prefs_service.dart';
import 'package:remas_land/core/supabase/supabase_sync_service.dart';
import 'package:remas_land/features/account/data/account_repository_impl.dart';
import 'package:remas_land/features/account/domain/account_repository.dart';
import 'package:remas_land/features/account/presentation/bloc/account_bloc.dart';
import 'package:remas_land/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:remas_land/features/cart/data/cart_repository_impl.dart';
import 'package:remas_land/features/cart/data/orders_repository_impl.dart';
import 'package:remas_land/features/cart/domain/cart_repository.dart';
import 'package:remas_land/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:remas_land/features/cart/presentation/bloc/orders_bloc.dart';
import 'package:remas_land/features/catalog/data/catalog_repository_impl.dart';
import 'package:remas_land/features/catalog/data/supabase_products_service.dart';
import 'package:remas_land/features/catalog/domain/catalog_repository.dart';
import 'package:remas_land/features/catalog/presentation/bloc/catalog_bloc.dart';
import 'package:remas_land/features/home/data/home_repository_impl.dart';
import 'package:remas_land/features/home/domain/home_repository.dart';
import 'package:remas_land/features/home/presentation/bloc/home_bloc.dart';
import 'package:remas_land/features/search/data/search_repository_impl.dart';
import 'package:remas_land/features/search/domain/search_repository.dart';
import 'package:remas_land/features/wallet/data/wallet_repository_impl.dart';
import 'package:remas_land/features/wallet/domain/wallet_repository.dart';
import 'package:remas_land/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Builds the root [MultiRepositoryProvider] & [MultiBlocProvider] dependency tree.
class AppDependencies extends StatelessWidget {
  const AppDependencies({
    required this.database,
    required this.sharedPreferences,
    required this.child,
    this.supabaseClient,
    super.key,
  });

  final AppDatabase database;
  final SharedPreferences sharedPreferences;
  final SupabaseClient? supabaseClient;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppDatabase>.value(value: database),
        RepositoryProvider<SharedPreferences>.value(value: sharedPreferences),
        RepositoryProvider<PrefsService>(
          create: (_) => PrefsService(sharedPreferences),
        ),
        RepositoryProvider<CatalogDao>.value(value: database.catalogDao),
        RepositoryProvider<CartDao>.value(value: database.cartDao),
        RepositoryProvider<OrdersDao>.value(value: database.ordersDao),
        RepositoryProvider<WalletDao>.value(value: database.walletDao),
        RepositoryProvider<AccountDao>.value(value: database.accountDao),
        RepositoryProvider<SupabaseProductsService>(
          create: (_) =>
              SupabaseProductsService(client: supabaseClient, db: database),
        ),
        RepositoryProvider<SupabaseSyncService>(
          create: (ctx) => SupabaseSyncService(
            client: supabaseClient,
            db: database,
            productsService: ctx.read<SupabaseProductsService>(),
          ),
        ),
        RepositoryProvider<HomeRepository>(
          create: (ctx) => HomeRepositoryImpl(ctx.read<CatalogDao>()),
        ),
        RepositoryProvider<CatalogRepository>(
          create: (ctx) => CatalogRepositoryImpl(ctx.read<CatalogDao>()),
        ),
        RepositoryProvider<CartRepository>(
          create: (ctx) => CartRepositoryImpl(
            cartDao: ctx.read<CartDao>(),
            catalogDao: ctx.read<CatalogDao>(),
            prefs: ctx.read<PrefsService>(),
          ),
          dispose: (repo) => (repo as CartRepositoryImpl).dispose(),
        ),
        RepositoryProvider<OrdersRepository>(
          create: (ctx) => OrdersRepositoryImpl(
            ordersDao: ctx.read<OrdersDao>(),
            cartDao: ctx.read<CartDao>(),
            cartRepository: ctx.read<CartRepository>(),
            prefs: ctx.read<PrefsService>(),
            catalogDao: ctx.read<CatalogDao>(),
          ),
        ),
        RepositoryProvider<AccountRepository>(
          create: (ctx) => AccountRepositoryImpl(
            accountDao: ctx.read<AccountDao>(),
            prefs: ctx.read<PrefsService>(),
          ),
        ),
        RepositoryProvider<SearchRepository>(
          create: (ctx) => SearchRepositoryImpl(ctx.read<CatalogDao>()),
        ),
        RepositoryProvider<WalletRepository>(
          create: (ctx) => WalletRepositoryImpl(
            walletDao: ctx.read<WalletDao>(),
            prefs: ctx.read<PrefsService>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AppSettingsCubit>(
            create: (ctx) => AppSettingsCubit(ctx.read<PrefsService>()),
          ),
          BlocProvider<AuthCubit>(
            create: (ctx) => AuthCubit(ctx.read<PrefsService>()),
          ),
          BlocProvider<HomeBloc>(
            create: (ctx) => HomeBloc(
              homeRepository: ctx.read<HomeRepository>(),
              supabaseProductsService: ctx.read<SupabaseProductsService>(),
              supabaseSyncService: ctx.read<SupabaseSyncService>(),
            )..add(const HomeStarted()),
          ),
          BlocProvider<CatalogBloc>(
            create: (ctx) =>
                CatalogBloc(ctx.read<CatalogRepository>())
                  ..add(const CatalogStarted()),
          ),
          BlocProvider<CartBloc>(
            create: (ctx) =>
                CartBloc(ctx.read<CartRepository>())..add(const CartStarted()),
          ),
          BlocProvider<OrdersBloc>(
            create: (ctx) =>
                OrdersBloc(ctx.read<OrdersRepository>())
                  ..add(const OrdersStarted()),
          ),
          BlocProvider<AccountBloc>(
            create: (ctx) =>
                AccountBloc(ctx.read<AccountRepository>())
                  ..add(const AccountStarted()),
          ),
          BlocProvider<WalletBloc>(
            create: (ctx) =>
                WalletBloc(ctx.read<WalletRepository>())
                  ..add(const WalletStarted()),
          ),
        ],
        child: child,
      ),
    );
  }
}
