import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../blocs/auth/auth_cubit.dart';
import '../models/auth_user.dart';
import '../core/theme/app_colors.dart';

import 'change_password_dialog.dart';

class _NavItem {
  const _NavItem(this.label, this.path);
  final String label;
  final String path;
}

const _navItems = [
  _NavItem('Dashboard', '/'),
  _NavItem('Vehicles', '/vehicles'),
  _NavItem('Service Records', '/services'),
];

/// Top navbar (wide screens) / drawer (narrow screens) around every page.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  bool _isActive(String path) =>
      path == '/' ? location == '/' : location.startsWith(path);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 60,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        scrolledUnderElevation: 1,
        shadowColor: const Color(0x1A000000),
        titleSpacing: wide ? 30 : 0,
        title: const _Brand(),
        actions: wide
            ? [
                for (final item in _navItems)
                  _NavLink(
                    label: item.label,
                    path: item.path,
                    active: _isActive(item.path),
                  ),
                const _UserMenu(),
                const SizedBox(width: 15),
              ]
            : null,
      ),
      drawer: wide
          ? null
          : Drawer(
              backgroundColor: Colors.white,
              child: SafeArea(
                child: ListView(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: _Brand(),
                    ),
                    const Divider(height: 1),
                    for (final item in _navItems)
                      ListTile(
                        title: Text(item.label),
                        selected: _isActive(item.path),
                        selectedColor: AppColors.primary,
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go(item.path);
                        },
                      ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: const Text('Change password'),
                      onTap: () {
                        final navigator = Navigator.of(context);
                        navigator.pop();
                        showChangePasswordDialog(navigator.context);
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.logout),
                      title: const Text('Logout'),
                      onTap: () {
                        Navigator.of(context).pop();
                        context.read<AuthCubit>().logout();
                      },
                    ),
                  ],
                ),
              ),
            ),
      body: child,
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.directions_car_rounded, color: AppColors.primary, size: 22),
        SizedBox(width: 8),
        Flexible(
          child: Text(
            'Vehicle Service Management',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    required this.label,
    required this.path,
    required this.active,
  });

  final String label;
  final String path;
  final bool active;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.active || _hover;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: () => context.go(widget.path),
          child: Container(
            padding: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: widget.active ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              widget.label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: highlighted ? AppColors.primary : AppColors.textLabel,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _UserMenu extends StatelessWidget {
  const _UserMenu();

  @override
  Widget build(BuildContext context) {
    final AuthUser? user =
        context.select<AuthCubit, AuthUser?>((c) => c.state.user);
    final name = (user?.name.isNotEmpty ?? false) ? user!.name : 'Admin';

    return PopupMenuButton<String>(
      tooltip: 'Account',
      offset: const Offset(0, 48),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      onSelected: (value) {
        if (value == 'password') showChangePasswordDialog(context);
        if (value == 'logout') context.read<AuthCubit>().logout();
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHeading,
                ),
              ),
              Text(
                user?.role ?? '',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'password',
          child: Row(
            children: [
              Icon(Icons.lock_outline, size: 18),
              SizedBox(width: 10),
              Text('Change password'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(
            children: [
              Icon(Icons.logout, size: 18),
              SizedBox(width: 10),
              Text('Logout'),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.primary,
              child: Text(
                name.substring(0, 1).toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textLabel,
              ),
            ),
            const Icon(Icons.arrow_drop_down, color: AppColors.textLabel),
          ],
        ),
      ),
    );
  }
}
