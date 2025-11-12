// lib/screens/users/login_view.dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:sistema_creditos_app/screens/users/register_view.dart';
import 'package:sistema_creditos_app/screens/users/forgot_password_view.dart';
import '../../services/users/users_api.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // 1) Login (guarda tokens)
      await usersApi.login(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );

      // 2) FCM tras login
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await usersApi.updateFcmToken(token);
      }

      // 3) Traer usuario y guardarlo en cache
      final me = await usersApi.me();
      await usersApi.saveUserToStorage(me);

      if (!mounted) return;

      // 4) Decidir ruta según rol
      final r = (me.role ?? '').toString().toLowerCase().trim();
      final isAdmin = r == 'admin' || r == 'administrador' || r == 'staff';
      final target = isAdmin ? '/admin' : '/home';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFE60000),
          content: Text(
            isAdmin
                ? 'Bienvenido al panel SmartSales365'
                : 'Bienvenido a SmartSales365',
          ),
        ),
      );

      Navigator.of(context).pushNamedAndRemoveUntil(target, (route) => false);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const colors = _SSColors();

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // HEADER tipo MediaMarkt
                  Container(
                    height: 150,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        begin: Alignment(-1, 0),
                        end: Alignment(1, 0),
                        colors: [
                          Color(0xFFE60000),
                          Color(0xFFB00000),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE60000).withOpacity(0.45),
                          blurRadius: 30,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -40,
                          top: -30,
                          child: Opacity(
                            opacity: 0.18,
                            child: Icon(
                              Icons.shopping_bag_rounded,
                              size: 210,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Positioned(
                          left: -30,
                          bottom: -40,
                          child: Opacity(
                            opacity: 0.16,
                            child: Icon(
                              Icons.tv_rounded,
                              size: 190,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              const _LogoBoxSS(),
                              const SizedBox(width: 16),
                              const Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "SmartSales365",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      "Créditos, ventas y clientes al estilo retail.",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // CARD FORM
                  Card(
                    color: colors.surface,
                    elevation: 8,
                    shadowColor: Colors.black.withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Iniciar sesión",
                                style: TextStyle(
                                  color: Color(0xFF111827),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "Accede a tu panel de ventas y créditos.",
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),

                            // CORREO
                            _LabeledFieldSS(
                              label: "Correo electrónico",
                              child: TextFormField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                style: const TextStyle(
                                  color: Color(0xFF111827), // texto visible
                                  fontSize: 14,
                                ),
                                cursorColor: const Color(0xFFE60000),
                                decoration: _inputDecorationSS(
                                  hint: "tucorreo@empresa.com",
                                  icon: Icons.alternate_email_rounded,
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return "Ingresa tu correo";
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(height: 14),

                            // CONTRASEÑA
                            _LabeledFieldSS(
                              label: "Contraseña",
                              child: TextFormField(
                                controller: _passCtrl,
                                obscureText: _obscure,
                                style: const TextStyle(
                                  color: Color(0xFF111827), // texto visible
                                  fontSize: 14,
                                ),
                                cursorColor: const Color(0xFFE60000),
                                decoration: _inputDecorationSS(
                                  hint: "••••••••",
                                  icon: Icons.lock_outline_rounded,
                                ).copyWith(
                                  suffixIcon: IconButton(
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_rounded
                                          : Icons.visibility_off_rounded,
                                      color: const Color(0xFF9CA3AF),
                                    ),
                                  ),
                                ),
                                validator: (v) =>
                                    (v == null || v.isEmpty)
                                        ? "Ingresa tu contraseña"
                                        : null,
                              ),
                            ),

                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _loading
                                    ? null
                                    : () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                const ForgotPasswordView(),
                                          ),
                                        );
                                      },
                                child: const Text(
                                  "¿Olvidaste tu contraseña?",
                                  style: TextStyle(
                                    color: Color(0xFF4B5563),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),

                            if (_error != null) ...[
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  _error!,
                                  style: const TextStyle(
                                    color: Color(0xFFDC2626),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 14),
                            SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: _loading ? null : _submit,
    style: ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 3,
    ).copyWith(
      backgroundColor: MaterialStateProperty.resolveWith<Color>(
        (states) {
          if (states.contains(MaterialState.disabled)) {
            // rojo un poquito más claro cuando está cargando
            return const Color(0xFFE60000).withOpacity(0.85);
          }
          return const Color(0xFFE60000);
        },
      ),
      foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
    ),
    child: _loading
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              SizedBox(
                height: 18,
                width: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 10),
              Text(
                "Entrando...",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          )
        : const Text(
            "Entrar",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
  ),
)
,

                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  "¿Nuevo en SmartSales365?",
                                  style: TextStyle(
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _loading
                                      ? null
                                      : () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const RegisterView(),
                                            ),
                                          );
                                        },
                                  child: const Text(
                                    "Crear cuenta",
                                    style: TextStyle(
                                      color: Color(0xFFE60000),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 10,
                    children: const [
                      _ChipInfoSS(
                        icon: Icons.dashboard_customize_outlined,
                        text: "Dashboard en tiempo real",
                      ),
                      _ChipInfoSS(
                        icon: Icons.point_of_sale_outlined,
                        text: "Ventas omnicanal",
                      ),
                      _ChipInfoSS(
                        icon: Icons.people_alt_outlined,
                        text: "Clientes y créditos",
                      ),
                      _ChipInfoSS(
                        icon: Icons.analytics_outlined,
                        text: "Reportes inteligentes",
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Center(
                    child: Text(
                      "© 2025 SmartSales365 • Plataforma de gestión de ventas",
                      style: TextStyle(
                        color: Color(0xFF9CA3AF),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static InputDecoration _inputDecorationSS({
    required String hint,
    required IconData icon,
  }) {
    const borderColor = Color(0xFFE5E7EB);
    const focusColor = Color(0xFFE60000);

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
      prefixIcon: Icon(icon, color: Color(0xFF9CA3AF)),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding:
          const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: focusColor,
          width: 1.8,
        ),
      ),
    );
  }
}

/* ---------- Paleta & auxiliares estilo MediaMarkt ---------- */

class _SSColors {
  const _SSColors();

  Color get bg => const Color(0xFFF3F4F6);        // gris muy claro
  Color get surface => Colors.white;              // cards
  Color get primary => const Color(0xFFE60000);   // rojo principal
  Color get primaryDark => const Color(0xFFB00000); // rojo oscuro
}

class _LogoBoxSS extends StatelessWidget {
  const _LogoBoxSS();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      width: 64,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withOpacity(0.7),
          width: 1.6,
        ),
      ),
      child: const Icon(
        Icons.flash_on_rounded,
        color: Colors.white,
        size: 34,
      ),
    );
  }
}

class _LabeledFieldSS extends StatelessWidget {
  final String label;
  final Widget child;
  const _LabeledFieldSS({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF374151),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _ChipInfoSS extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ChipInfoSS({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF4B5563)),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF4B5563),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
