import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/favorites_provider.dart';
import 'providers/category_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/cart_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ECommerceApp());
}

class ECommerceApp extends StatelessWidget {
  const ECommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
      ],
      child: MaterialApp(
        title: 'ShopEase',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C63FF),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF8F8FC),
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            elevation: 0,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          snackBarTheme: SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

// ════════════════════════════════════════════
//  AUTH WRAPPER — watches auth state
// ════════════════════════════════════════════

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // Show splash while checking auth state
    if (authProvider.status == AuthStatus.uninitialized) {
      return const SplashScreen();
    }

    // Authenticated → show main app + load data
    if (authProvider.status == AuthStatus.authenticated) {
      return const _AuthenticatedApp();
    }

    // Unauthenticated → show login/register
    return LoginScreen();
  }
}

// ════════════════════════════════════════════
//  AUTHENTICATED APP — Main navigation shell
// ════════════════════════════════════════════

class _AuthenticatedApp extends StatefulWidget {
  const _AuthenticatedApp();

  @override
  State<_AuthenticatedApp> createState() => _AuthenticatedAppState();
}

class _AuthenticatedAppState extends State<_AuthenticatedApp> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      // Load products and user-specific favorites
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.user?.uid;

      context.read<ProductProvider>().initialize();
      context.read<FavoritesProvider>().loadFavorites(userId: userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isTablet = screenWidth >= 600;

    final navIconSize = screenWidth < 360 ? 20.0 : (isTablet ? 26.0 : 24.0);
    final navLabelFont = screenWidth < 360 ? 9.0 : (isTablet ? 12.0 : 10.0);
    final navHeight = screenHeight * (isTablet ? 0.075 : 0.065);

    // ── Tablet: NavigationRail on the left ──
    if (isTablet) {
      return DefaultTabController(
        length: 4,
        child: Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex:
                    DefaultTabController.of(context).index,
                onDestinationSelected: (index) {
                  DefaultTabController.of(context).animateTo(index);
                },
                labelType: NavigationRailLabelType.all,
                selectedLabelTextStyle: TextStyle(
                  fontSize: navLabelFont,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF6C63FF),
                ),
                unselectedLabelTextStyle: TextStyle(
                  fontSize: navLabelFont,
                  color: Colors.grey,
                ),
                selectedIconTheme:
                    const IconThemeData(color: Color(0xFF6C63FF)),
                unselectedIconTheme:
                    const IconThemeData(color: Colors.grey),
                destinations: [
                  NavigationRailDestination(
                    icon: Icon(Icons.home_outlined, size: navIconSize),
                    selectedIcon: Icon(Icons.home, size: navIconSize),
                    label: Text('Home'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.category_outlined, size: navIconSize),
                    selectedIcon: Icon(Icons.category, size: navIconSize),
                    label: Text('Categories'),
                  ),
                  NavigationRailDestination(
                    icon:
                        Icon(Icons.shopping_cart_outlined, size: navIconSize),
                    selectedIcon: Icon(Icons.shopping_cart, size: navIconSize),
                    label: Text('Cart'),
                  ),
                  NavigationRailDestination(
                    icon: Icon(Icons.favorite_border, size: navIconSize),
                    selectedIcon: Icon(Icons.favorite, size: navIconSize),
                    label: Text('Favorites'),
                  ),
                ],
              ),
              const VerticalDivider(thickness: 1, width: 1),
              const Expanded(child: _TabView()),
            ],
          ),
        ),
      );
    }

    // ── Phone: Bottom TabBar ──
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: const _TabView(),
        bottomNavigationBar: Container(
          height: navHeight,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: TabBar(
            tabs: [
              Tab(
                icon: Icon(Icons.home_outlined, size: navIconSize),
                text: 'Home',
              ),
              Tab(
                icon: Icon(Icons.category_outlined, size: navIconSize),
                text: 'Categories',
              ),
              Tab(
                icon: Icon(Icons.shopping_cart_outlined, size: navIconSize),
                text: 'Cart',
              ),
              Tab(
                icon: Icon(Icons.favorite_border, size: navIconSize),
                text: 'Favorites',
              ),
            ],
            labelColor: const Color(0xFF6C63FF),
            unselectedLabelColor: Colors.grey[400],
            indicatorColor: const Color(0xFF6C63FF),
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: TextStyle(
                fontSize: navLabelFont, fontWeight: FontWeight.w600),
            unselectedLabelStyle: TextStyle(fontSize: navLabelFont),
            dividerColor: Colors.transparent,
          ),
        ),
      ),
    );
  }
}

class _TabView extends StatelessWidget {
  const _TabView();

  @override
  Widget build(BuildContext context) {
    return const TabBarView(
      children: [
        HomeScreen(),
        CategoriesScreen(),
        CartScreen(),
        FavoritesScreen(),
      ],
    );
  }
}