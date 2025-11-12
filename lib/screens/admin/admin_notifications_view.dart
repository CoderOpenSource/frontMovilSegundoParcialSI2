// lib/screens/admin/admin_notifications_view.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sistema_creditos_app/services/notificaciones/notificaciones_api2.dart';
import 'package:sistema_creditos_app/services/users/users_api.dart';
import 'widgets/admin_drawer.dart';

class AdminNotificationsView extends StatefulWidget {
  const AdminNotificationsView({super.key});

  @override
  State<AdminNotificationsView> createState() =>
      _AdminNotificationsViewState();
}

class _AdminNotificationsViewState extends State<AdminNotificationsView> {
  bool _loading = true;
  String? _error;

  int _page = 1;
  final int _pageSize = 20;
  bool _hasMore = false;

  // filtros rápidos: hoy / 7 días / 30 días
  String? _filtro = 'hoy';
  DateTime? _desde;
  DateTime? _hasta;

  final List<NotificacionItem> _items = [];

  // para el drawer
  String _userName = 'Administrador';
  String _role = 'ADMIN';

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetch(reset: true);
  }

  Future<void> _loadUser() async {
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

  Future<void> _fetch({bool reset = false}) async {
    if (reset) {
      setState(() {
        _loading = true;
        _error = null;
        _page = 1;
        _items.clear();
      });
    } else {
      setState(() => _loading = true);
    }

    try {
      final res = await notificacionesApi.list(
        page: _page,
        pageSize: _pageSize,
        filtro: _filtro,
        desde: _desde != null ? DateFormat('yyyy-MM-dd').format(_desde!) : null,
        hasta: _hasta != null ? DateFormat('yyyy-MM-dd').format(_hasta!) : null,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(res.results);
        _hasMore = res.next != null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    _page += 1;
    await _fetch(reset: false);
  }

  void _setQuickFilter(String? filtro) {
    setState(() {
      _filtro = filtro; // 'hoy'|'7d'|'30d'|null
      _desde = null;
      _hasta = null;
    });
    _fetch(reset: true);
  }

  Future<void> _pickDesde() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _desde ?? now,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      setState(() => _desde = picked);
    }
  }

  Future<void> _pickHasta() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _hasta ?? now,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      setState(() => _hasta = picked);
    }
  }

  void _applyRange() {
    setState(() => _filtro = null);
    _fetch(reset: true);
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    return DateFormat('dd/MM/yyyy HH:mm').format(dt.toLocal());
  }

  Color _chipColor(bool leido) =>
      leido ? const Color(0xFF16A34A) : const Color(0xFFE30613);

  @override
  Widget build(BuildContext context) {
    const mediaMarktRed = Color(0xFFE30613);
    const bgPage = Color(0xFFF4F4F5); // gris muy claro
    const surface = Colors.white;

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
          'Notificaciones del negocio',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      drawer: AdminDrawer(
        userName: _userName,
        role: _role,
        current: AdminPage.notificaciones,
      ),
      body: Column(
        children: [
          // —— Header resumen —— //
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: surface,
            child: Row(
              children: [
                const Icon(Icons.notifications_active_outlined,
                    color: mediaMarktRed),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hola, $_userName. Aquí ves las alertas clave del negocio en tiempo real.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF4B5563),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // —— Filtros —— //
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Card(
              color: surface,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Filtrar notificaciones',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Metas alcanzadas, ventas grandes, stock crítico, reportes listos.',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _FilterPill(
                          label: 'Hoy',
                          selected: _filtro == 'hoy',
                          onTap: () => _setQuickFilter('hoy'),
                        ),
                        _FilterPill(
                          label: 'Últimos 7 días',
                          selected: _filtro == '7d',
                          onTap: () => _setQuickFilter('7d'),
                        ),
                        _FilterPill(
                          label: 'Últimos 30 días',
                          selected: _filtro == '30d',
                          onTap: () => _setQuickFilter('30d'),
                        ),
                        _FilterPill(
                          label: 'Rango personalizado',
                          selected: _filtro == null &&
                              (_desde != null || _hasta != null),
                          onTap: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickDesde,
                            icon: const Icon(Icons.date_range),
                            label: Text(
                              _desde == null
                                  ? 'Desde'
                                  : DateFormat('dd/MM/yyyy').format(_desde!),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickHasta,
                            icon: const Icon(Icons.date_range),
                            label: Text(
                              _hasta == null
                                  ? 'Hasta'
                                  : DateFormat('dd/MM/yyyy').format(_hasta!),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: mediaMarktRed,
                          ),
                          onPressed: _applyRange,
                          child: const Text('Aplicar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // —— Lista —— //
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _fetch(reset: true),
              child: _error != null
                  ? ListView(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            'Error: $_error',
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ],
                    )
                  : _loading && _items.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : _items.isEmpty
                          ? ListView(
                              padding: const EdgeInsets.all(24),
                              children: const [
                                SizedBox(height: 80),
                                Icon(Icons.notifications_none,
                                    size: 52, color: Color(0xFF9CA3AF)),
                                SizedBox(height: 12),
                                Center(
                                  child: Text(
                                    'No hay notificaciones para el filtro seleccionado',
                                    style: TextStyle(
                                      color: Color(0xFF6B7280),
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(12, 0, 12, 12),
                              itemCount:
                                  _items.length + (_hasMore ? 1 : 0),
                              itemBuilder: (ctx, i) {
                                if (i >= _items.length) {
                                  _loadMore();
                                  return const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                      ),
                                    ),
                                  );
                                }
                                final n = _items[i];
                                return Card(
                                  color: surface,
                                  elevation: 1.5,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: ListTile(
                                    leading: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEE2E2),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.notifications,
                                        color: mediaMarktRed,
                                      ),
                                    ),
                                    contentPadding:
                                        const EdgeInsets.fromLTRB(
                                            14, 10, 14, 10),
                                    title: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            n.titulo,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF111827),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _chipColor(n.leido)
                                                .withOpacity(0.08),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: _chipColor(n.leido)
                                                  .withOpacity(0.35),
                                            ),
                                          ),
                                          child: Text(
                                            n.leido ? 'LEÍDA' : 'NUEVA',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: _chipColor(n.leido),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            n.mensaje,
                                            style: const TextStyle(
                                              color: Color(0xFF4B5563),
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'Fecha: ${_formatDate(n.fechaCreacion)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF9CA3AF),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    onTap: () {
                                      // futuro: navegación según tipo de notificación
                                    },
                                  ),
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
    );
  }
}

// Pill roja tipo Mediamarkt para filtros
class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const mediaMarktRed = Color(0xFFE30613);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? mediaMarktRed : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: mediaMarktRed,
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : mediaMarktRed,
          ),
        ),
      ),
    );
  }
}
