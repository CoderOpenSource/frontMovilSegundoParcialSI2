import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sistema_creditos_app/services/ventas/ventas_api.dart';

Future<void> showAdminVentaDetailModal(BuildContext context, Venta venta) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (_) => _AdminVentaDetailSheet(venta: venta),
  );
}

class _AdminVentaDetailSheet extends StatelessWidget {
  final Venta venta;
  const _AdminVentaDetailSheet({required this.venta});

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

  // ==== Cliente / usuario ====

  Map<String, dynamic> get _usuario => venta.usuario ?? {};

  String get _clienteNombre {
    final full = (_usuario['full_name'] ?? '').toString().trim();
    if (full.isNotEmpty) return full;

    final fn = (_usuario['first_name'] ?? '').toString().trim();
    final ln = (_usuario['last_name'] ?? '').toString().trim();
    final combo = ('$fn $ln').trim();
    if (combo.isNotEmpty) return combo;

    return (_usuario['username'] ?? '—').toString();
  }

  String get _clienteCi =>
      (_usuario['ci'] ?? _usuario['documento'] ?? '—').toString();

  String get _clienteEmail =>
      (_usuario['email'] ?? '—').toString();

  String get _clienteTelefono =>
      (_usuario['telefono'] ?? _usuario['phone'] ?? '—').toString();

  @override
  Widget build(BuildContext context) {
    const mediaMarktRed = Color(0xFFE30613);
    final dfDate = DateFormat('dd/MM/yyyy HH:mm');

    return SafeArea(
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, controller) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  height: 4,
                  width: 46,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.point_of_sale_outlined,
                          color: mediaMarktRed),
                      const SizedBox(width: 8),
                      Text(
                        'Venta #${venta.id}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Cerrar',
                        icon:
                            const Icon(Icons.close, color: Color(0xFF6B7280)),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    controller: controller,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      // Estados + fechas
                      Card(
                        color: Colors.white,
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding:
                              const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _chip(
                                    text: venta.estado.toUpperCase(),
                                    color: _badgeColor(venta.estado),
                                  ),
                                  _chip(
                                    text: venta.fulfillmentStatus
                                        .toUpperCase(),
                                    color: _fulfillmentColor(
                                        venta.fulfillmentStatus),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Fecha de venta: ${_formatFecha(venta.fechaVenta)}',
                                style: const TextStyle(
                                  color: Color(0xFF4B5563),
                                ),
                              ),
                              if (venta.envioFechaEnvio != null)
                                Text(
                                  '📦 Enviado: ${dfDate.format(venta.envioFechaEnvio!.toLocal())}',
                                  style: const TextStyle(
                                      color: Color(0xFF4B5563)),
                                ),
                              if (venta.envioFechaEntrega != null)
                                Text(
                                  '✅ Entregado: ${dfDate.format(venta.envioFechaEntrega!.toLocal())}',
                                  style: const TextStyle(
                                      color: Color(0xFF4B5563)),
                                ),
                              if ((venta.envioCourier?.isNotEmpty ?? false) ||
                                  (venta.envioTracking?.isNotEmpty ?? false))
                                Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    'Courier: ${venta.envioCourier ?? '-'}  ·  Tracking: ${venta.envioTracking ?? '-'}',
                                    style: const TextStyle(
                                      color: Color(0xFF9CA3AF),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ==== Cliente ====
                      Card(
                        color: Colors.white,
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding:
                              const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Cliente',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _row('Nombre', _clienteNombre),
                              const SizedBox(height: 6),
                              _row('CI/NIT', _clienteCi),
                              const SizedBox(height: 6),
                              _row('Email', _clienteEmail),
                              const SizedBox(height: 6),
                              _row('Teléfono', _clienteTelefono),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Productos',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(height: 8),

                      ...venta.detalles.map((d) {
                        final nombre = (d.producto['nombre'] ?? '').toString();
                        final cant = d.cantidad;
                        final unit = d.precioUnitario;
                        final line = unit * cant;
                        return Card(
                          color: Colors.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(
                              nombre.isEmpty
                                  ? 'Producto #${d.id}'
                                  : nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111827),
                              ),
                            ),
                            subtitle: Text(
                              'x$cant · Unit: ${_money(unit)}',
                              style: const TextStyle(
                                color: Color(0xFF6B7280),
                              ),
                            ),
                            trailing: Text(
                              _money(line),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                        );
                      }).toList(),

                      const SizedBox(height: 12),

                      Card(
                        color: Colors.white,
                        elevation: 1.5,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding:
                              const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Resumen de pago',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: Color(0xFF111827),
                                ),
                              ),
                              const SizedBox(height: 8),
                              _row(
                                'Total',
                                _money(venta.total),
                              ),
                              const SizedBox(height: 6),
                              _row(
                                'Tipo de pago',
                                (venta.tipoPago?['nombre'] ?? '—')
                                    .toString(),
                              ),
                              if ((venta.referenciaPago ?? '').isNotEmpty)
                                const SizedBox(height: 6),
                              if ((venta.referenciaPago ?? '').isNotEmpty)
                                _row(
                                  'Referencia',
                                  venta.referenciaPago!,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(String a, String b) {
    return Row(
      children: [
        Expanded(
          child: Text(
            a,
            style: const TextStyle(
              color: Color(0xFF6B7280),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          b,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF111827),
          ),
        ),
      ],
    );
  }

  Widget _chip({required String text, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}
