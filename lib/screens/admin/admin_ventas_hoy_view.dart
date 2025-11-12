import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sistema_creditos_app/services/users/users_api.dart';
import 'package:sistema_creditos_app/services/ventas/ventas_api.dart';

import 'widgets/admin_drawer.dart';
import 'admin_venta_detail_modal.dart';

class AdminVentasHoyView extends StatefulWidget {
  const AdminVentasHoyView({super.key});

  @override
  State<AdminVentasHoyView> createState() => _AdminVentasHoyViewState();
}

class _AdminVentasHoyViewState extends State<AdminVentasHoyView> {
  bool _loading = true;
  String? _error;

  int _page = 1;
  final int _pageSize = 20;
  bool _hasMore = false;

  final List<Venta> _items = [];

  // Para el drawer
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
        _hasMore = false;
      });
    } else {
      setState(() => _loading = true);
    }

    try {
      final res = await ventasApi.listHoy(page: _page, pageSize: _pageSize);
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

  String _money(double v) => 'Bs ${v.toStringAsFixed(2)}';

  Color _badgeColor(String s) {
    switch (s) {
      case 'pagado':
        return const Color(0xFF16A34A);
      case 'pendiente':
        return const Color(0xFFF59E0B);
      case 'fallido':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF64748B);
    }
  }

  Color _fulfillmentColor(String s) {
    switch (s) {
      case 'preparando':
        return const Color(0xFF94A3B8);
      case 'enviado':
        return const Color(0xFF0284C7);
      case 'entregado':
        return const Color(0xFF22C55E);
      case 'devuelto':
        return const Color(0xFFEAB308);
      case 'cancelado':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF64748B);
    }
  }

  String _formatFecha(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      return DateFormat('dd/MM/yyyy HH:mm').format(dt);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    const mediaMarktRed = Color(0xFFE30613);
    const bgPage = Color(0xFFF4F4F5); // gris claro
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
              colors: [Color(0xFF111827), mediaMarktRed],
            ),
          ),
        ),
        title: const Text(
          'Ventas de hoy',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      drawer: AdminDrawer(
        userName: _userName,
        role: _role,
        current: AdminPage.ventasHoy,
      ),
      body: Column(
        children: [
          // Header descripción
          Container(
            width: double.infinity,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: surface,
            child: Row(
              children: [
                const Icon(Icons.today_rounded, color: mediaMarktRed),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Hola, $_userName. Aquí ves todas las ventas confirmadas/pagadas de la jornada actual.',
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

          // Lista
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
                            style:
                                const TextStyle(color: Colors.redAccent),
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
                                Icon(Icons.receipt_long_outlined,
                                    size: 52, color: Color(0xFF9CA3AF)),
                                SizedBox(height: 12),
                                Center(
                                  child: Text(
                                    'No hay ventas registradas hoy.',
                                    style: TextStyle(
                                      color: Color(0xFF6B7280),
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                  12, 8, 12, 12),
                              itemCount:
                                  _items.length + (_hasMore ? 1 : 0),
                              itemBuilder: (ctx, i) {
                                if (i >= _items.length) {
                                  _loadMore();
                                  return const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2.5),
                                    ),
                                  );
                                }
                                final v = _items[i];
                                return Card(
                                  color: surface,
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: ListTile(
                                    contentPadding:
                                        const EdgeInsets.fromLTRB(
                                            14, 10, 14, 10),
                                    leading: Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE5E7EB),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.point_of_sale_outlined,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                    title: Row(
                                      children: [
                                        Text(
                                          '#${v.id}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF111827),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2),
                                          decoration: BoxDecoration(
                                            color: _badgeColor(v.estado)
                                                .withOpacity(0.08),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color:
                                                  _badgeColor(v.estado)
                                                      .withOpacity(0.35),
                                            ),
                                          ),
                                          child: Text(
                                            v.estado.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color:
                                                  _badgeColor(v.estado),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2),
                                          decoration: BoxDecoration(
                                            color: _fulfillmentColor(
                                                    v.fulfillmentStatus)
                                                .withOpacity(0.08),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: _fulfillmentColor(
                                                      v.fulfillmentStatus)
                                                  .withOpacity(0.35),
                                            ),
                                          ),
                                          child: Text(
                                            v.fulfillmentStatus
                                                .toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: _fulfillmentColor(
                                                  v.fulfillmentStatus),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    subtitle: Padding(
                                      padding:
                                          const EdgeInsets.only(top: 6),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Fecha: ${_formatFecha(v.fechaVenta)}',
                                            style: const TextStyle(
                                              color: Color(0xFF6B7280),
                                              fontSize: 12,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Total: ${_money(v.total)}',
                                            style: const TextStyle(
                                              color: Color(0xFF111827),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    trailing: const Icon(
                                      Icons.chevron_right_rounded,
                                      color: Color(0xFF9CA3AF),
                                    ),
                                    onTap: () => showAdminVentaDetailModal(
                                      context,
                                      v,
                                    ),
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
