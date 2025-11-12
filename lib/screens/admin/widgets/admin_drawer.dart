import 'package:flutter/material.dart';
import '../../../services/users/users_api.dart';

/// Secciones del panel admin (solo móvil)
enum AdminPage {
  home,
  resumenIa,      // 👈 NUEVO: resumen IA solo móvil
  ventasHoy,
  topProductosDia,
  ventasSemana,
  notificaciones,
}

class AdminDrawer extends StatelessWidget {
  final String userName;
  final String role;
  final AdminPage current;

  const AdminDrawer({
    super.key,
    required this.userName,
    required this.role,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    const bgDrawer = Color(0xFFF4F4F5);
    const mediaMarktRed = Color(0xFFE30613);

    return Drawer(
      backgroundColor: bgDrawer,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-1, 0),
                end: Alignment(1, 0),
                colors: [
                  Color(0xFF111827),
                  mediaMarktRed,
                ],
              ),
            ),
            accountName: Text(
              userName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            accountEmail: Text('Rol: ${role.toUpperCase()}'),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white10,
              child: Icon(Icons.admin_panel_settings, size: 28),
            ),
          ),

          // HOME / DASHBOARD
          _DrawerTile(
            title: 'Dashboard general',
            icon: Icons.dashboard_outlined,
            highlighted: current == AdminPage.home,
            onTap: () {
              if (current == AdminPage.home) {
                Navigator.pop(context);
              } else {
                Navigator.of(context).pushReplacementNamed('/admin');
              }
            },
          ),

          const _SectionHeader('IA'),

          _DrawerTile(
            title: 'Resumen IA',
            icon: Icons.smart_toy_outlined,
            highlighted: current == AdminPage.resumenIa,
            onTap: () {
              if (current == AdminPage.resumenIa) {
                Navigator.pop(context);
              } else {
                Navigator.of(context)
                    .pushReplacementNamed('/admin/resumen-ia');
              }
            },
          ),

          const _SectionHeader('ACCESOS RÁPIDOS'),

          _DrawerTile(
            title: 'Ventas de hoy',
            icon: Icons.today_rounded,
            highlighted: current == AdminPage.ventasHoy,
            onTap: () {
              if (current == AdminPage.ventasHoy) {
                Navigator.pop(context);
              } else {
                Navigator.of(context)
                    .pushReplacementNamed('/admin/ventas-hoy');
              }
            },
          ),
          _DrawerTile(
            title: 'Top productos del día',
            icon: Icons.emoji_events_outlined,
            highlighted: current == AdminPage.topProductosDia,
            onTap: () {
              if (current == AdminPage.topProductosDia) {
                Navigator.pop(context);
              } else {
                Navigator.of(context)
                    .pushReplacementNamed('/admin/top-productos-dia');
              }
            },
          ),
          _DrawerTile(
            title: 'Ventas semana actual',
            icon: Icons.trending_up_rounded,
            highlighted: current == AdminPage.ventasSemana,
            onTap: () {
              if (current == AdminPage.ventasSemana) {
                Navigator.pop(context);
              } else {
                Navigator.of(context)
                    .pushReplacementNamed('/admin/ventas-semana');
              }
            },
          ),

          const _SectionHeader('NOTIFICACIONES'),

          _DrawerTile(
            title: 'Notificaciones',
            icon: Icons.notifications_active_outlined,
            highlighted: current == AdminPage.notificaciones,
            onTap: () {
              if (current == AdminPage.notificaciones) {
                Navigator.pop(context);
              } else {
                Navigator.of(context)
                    .pushReplacementNamed('/admin/notificaciones');
              }
            },
          ),

          const Divider(color: Color(0xFFE5E7EB), height: 24),

          const _SectionHeader('CUENTA'),

          _DrawerTile(
            title: 'Cerrar sesión',
            icon: Icons.logout,
            highlighted: false,
            isDestructive: true,
            onTap: () async {
              final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Cerrar sesión'),
                      content: const Text(
                          '¿Seguro que quieres cerrar la sesión actual?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text('Salir'),
                        ),
                      ],
                    ),
                  ) ??
                  false;

              if (!confirmed) return;

              await usersApi.logout();
              if (!context.mounted) return;

              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/login', (r) => false);
            },
          ),
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool highlighted;
  final bool isDestructive;
  final VoidCallback onTap;

  const _DrawerTile({
    required this.title,
    required this.icon,
    required this.highlighted,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    const mediaMarktRed = Color(0xFFE30613);

    final Color baseText =
        isDestructive ? mediaMarktRed : const Color(0xFF111827);

    final tile = ListTile(
      leading: Icon(
        icon,
        color: highlighted ? Colors.white : baseText.withOpacity(0.8),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: highlighted ? Colors.white : baseText,
          fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
          fontSize: 14,
        ),
      ),
      onTap: onTap,
    );

    if (!highlighted) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: tile,
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: mediaMarktRed,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: mediaMarktRed.withOpacity(0.35),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: tile,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;

  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF6B7280),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          fontSize: 12,
        ),
      ),
    );
  }
}
