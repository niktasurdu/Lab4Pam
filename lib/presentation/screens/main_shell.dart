import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/home/home_cubit.dart';
import '../l10n/app_strings.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';

/// Ecranul principal cu bara de navigare jos (Home / Favorites).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final favoritesCount =
        context.select<HomeCubit, int>((c) => c.state.favoriteIds.length);

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            const HomeScreen(),
            FavoritesScreen(onBrowse: () => setState(() => _index = 0)),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: favoritesCount > 0,
              label: Text('$favoritesCount'),
              child: const Icon(Icons.favorite_border),
            ),
            selectedIcon: const Icon(Icons.favorite),
            label: l10n.favorites,
          ),
        ],
      ),
    );
  }
}
