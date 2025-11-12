import 'package:flutter/material.dart';
import 'package:sistema_creditos_app/services/users/users_api.dart';
import 'package:sistema_creditos_app/services/ventas/ventas_api.dart';

import 'widgets/admin_drawer.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  String _userName = 'Administrador';
  String _role = 'ADMIN';

  // KPIs (desde el backend)
  double _ventasHoy = 0;
  double _ventasMes = 0;
  double _ticketPromedio = 0;

  bool _loadingKpis = false;
  String? _kpiError;

  @override
  void initState() {
    super.initState();
    _loadCachedUser();
    _loadKpisFromBackend();
  }

  Future<void> _loadCachedUser() async {
    try {
      final u = await usersApi.getMineFromStorage();
      if (!mounted) return;
      setState(() {
        _userName = (u?.fullName.isNotEmpty == true
            ? u!.fullName
            : (u?.username ?? 'Administrador'));
        _role = (u?.role ?? 'ADMIN').toUpperCase();
      });
    } catch (_) {}
  }

  Future<void> _loadKpisFromBackend() async {
    setState(() {
      _loadingKpis = true;
      _kpiError = null;
    });

    try {
      final resumen = await ventasApi.resumenDashboard();
      if (!mounted) return;
      setState(() {
        _ventasHoy = resumen.ventasHoy;
        _ventasMes = resumen.ventasMes;
        _ticketPromedio = resumen.ticketPromedio;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _kpiError = 'No se pudo cargar el resumen de ventas';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error cargando KPIs: $e')),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _loadingKpis = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const bgPage = Color(0xFFF4F4F5);
    const surface = Colors.white;
    const mediaMarktRed = Color(0xFFE30613);
    const mediaMarktRedSoft = Color(0xFFEF4444);

    return Scaffold(
      backgroundColor: bgPage,
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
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
        ),
        title: const Text(
          'Panel administrador',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Refrescar usuario',
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              try {
                final fresh = await usersApi.me();
                await usersApi.saveUserToStorage(fresh);
                if (!mounted) return;
                setState(() {
                  _userName = fresh.fullName;
                  _role = (fresh.role ?? _role).toUpperCase();
                });
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('No se pudo refrescar: $e')),
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await usersApi.logout();
              if (!mounted) return;
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/login', (r) => false);
            },
          ),
        ],
      ),
      drawer: AdminDrawer(
        userName: _userName,
        role: _role,
        current: AdminPage.home,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await _loadCachedUser();
            await _loadKpisFromBackend();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Encabezado con saludo
                Card(
                  color: surface,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const CircleAvatar(
                          radius: 22,
                          backgroundColor: Color(0xFFE5E7EB),
                          child: Icon(Icons.person_outline,
                              color: Color(0xFF111827)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Hola, $_userName',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF111827),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Resumen rápido del desempeño de tu tienda.',
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: mediaMarktRed.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: mediaMarktRed.withOpacity(0.4),
                            ),
                          ),
                          child: Text(
                            _role,
                            style: const TextStyle(
                              color: mediaMarktRed,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // KPIs principales
                Row(
                  children: [
                    const Text(
                      'Resumen de ventas',
                      style: TextStyle(
                        color: Color(0xFF111827),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_loadingKpis)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
                if (_kpiError != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    _kpiError!,
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12,
                    ),
                  ),
                ],
                const SizedBox(height: 10),

                LayoutBuilder(
                  builder: (ctx, constraints) {
                    final isWide = constraints.maxWidth >= 640;
                    final crossAxisCount = isWide ? 3 : 1;

                    return GridView.count(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: isWide ? 2.1 : 2.0,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: [
                        _KpiCard(
                          icon: Icons.today_rounded,
                          iconColor: mediaMarktRedSoft,
                          label: 'Ventas de hoy',
                          value: 'Bs ${_ventasHoy.toStringAsFixed(2)}',
                          trendLabel: 'Comparado con ayer',
                        ),
                        _KpiCard(
                          icon: Icons.calendar_month_outlined,
                          iconColor: const Color(0xFF16A34A),
                          label: 'Ventas del mes',
                          value: 'Bs ${_ventasMes.toStringAsFixed(2)}',
                          trendLabel: 'Comparado con el mes pasado',
                        ),
                        _KpiCard(
                          icon: Icons.receipt_long_outlined,
                          iconColor: const Color(0xFF0EA5E9),
                          label: 'Ticket promedio',
                          value: 'Bs ${_ticketPromedio.toStringAsFixed(2)}',
                          trendLabel: 'Promedio por venta',
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Acciones rápidas
                const Text(
                  'Acciones rápidas',
                  style: TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 120,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _QuickActionCard(
                        icon: Icons.smart_toy_outlined,
                        label: 'Resumen IA',
                        description:
                            'Progreso del mes vs. predicción IA.',
                        onTap: () => Navigator.of(context)
                            .pushNamed('/admin/resumen-ia'),
                      ),
                      _QuickActionCard(
                        icon: Icons.bar_chart_rounded,
                        label: 'Ventas de hoy',
                        description: 'Lista rápida de ventas del día.',
                        onTap: () => Navigator.of(context)
                            .pushNamed('/admin/ventas-hoy'),
                      ),
                      _QuickActionCard(
                        icon: Icons.emoji_events_outlined,
                        label: 'Top productos',
                        description: 'Ranking de productos del día.',
                        onTap: () => Navigator.of(context)
                            .pushNamed('/admin/top-productos-dia'),
                      ),
                      _QuickActionCard(
                        icon: Icons.trending_up_rounded,
                        label: 'Semana actual',
                        description: 'Resumen de la semana en curso.',
                        onTap: () => Navigator.of(context)
                            .pushNamed('/admin/ventas-semana'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Bloque de notificaciones
                Card(
                  color: surface,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.notifications_active_outlined,
                            color: mediaMarktRed,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Notificaciones del negocio',
                                style: TextStyle(
                                  color: Color(0xFF111827),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Metas alcanzadas, alertas de stock y reportes listos para descargar.',
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context)
                              .pushNamed('/admin/notificaciones'),
                          style: TextButton.styleFrom(
                            foregroundColor: mediaMarktRedSoft,
                          ),
                          icon: Icon(Icons.arrow_forward_ios_rounded,
                              size: 14),
                          label: const Text(
                            'Ver',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String trendLabel;

  const _KpiCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.trendLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                color: Color(0xFF111827),
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const Spacer(),
            Text(
              trendLabel,
              style: const TextStyle(
                color: Color(0xFF9CA3AF),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const mediaMarktRed = Color(0xFFE30613);

    return Container(
      width: 210,
      margin: const EdgeInsets.only(right: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Card(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: mediaMarktRed, size: 22),
                const SizedBox(height: 10),
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
