import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_application_1/Common/AppColors.dart';
import 'package:flutter_application_1/Common/AppWidgets.dart';
import 'package:flutter_application_1/Common/AuthService.dart';
import 'package:flutter_application_1/Common/Formatos.dart';
import 'package:flutter_application_1/Common/Gasto.dart';
import 'package:flutter_application_1/Common/GastoService.dart';
import 'package:flutter_application_1/Common/PerfilService.dart';
import 'package:flutter_application_1/Common/Routers.dart';

/// Perfil: datos de la cuenta, presupuesto mensual y un resumen de los
/// gastos. Desde aquí se entra a Ajustes.
class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  final Stream<List<Gasto>> _gastos = GastoService.gastos;
  final Stream<double?> _presupuesto = PerfilService.presupuesto;

  Future<void> _editarNombre() async {
    final guardado = await mostrarAppSheet<bool>(context, const _NombreSheet());
    // El nombre vive en Firebase Auth, que no avisa por stream: se redibuja.
    if (guardado == true && mounted) setState(() {});
  }

  void _editarPresupuesto(double? actual) {
    mostrarAppSheet<void>(context, _PresupuestoSheet(actual: actual));
  }

  @override
  Widget build(BuildContext context) {
    final nombre = AuthService.nombre;
    return Scaffold(
      backgroundColor: kBackground,
      body: Container(
        decoration: kScreenBackground,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              AppTopBar(
                title: 'Perfil',
                onBack: () =>
                    context.canPop() ? context.pop() : context.go(ROUTE_HOME),
                action: AppIconButton(
                  icon: Icons.settings_outlined,
                  tooltip: 'Ajustes',
                  onPressed: () => context.push(ROUTE_SETTINGS),
                ),
              ),
              const SizedBox(height: 28),
              _Encabezado(nombre: nombre, correo: AuthService.correo),
              const SizedBox(height: 28),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    AppOptionTile(
                      icon: Icons.person_outline_rounded,
                      title: 'Nombre',
                      subtitle: nombre ?? 'Sin nombre',
                      onTap: _editarNombre,
                    ),
                    kOptionDivider,
                    StreamBuilder<double?>(
                      stream: _presupuesto,
                      builder: (context, presupuesto) {
                        final valor = presupuesto.data;
                        return AppOptionTile(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'Presupuesto mensual',
                          subtitle: valor == null
                              ? 'Sin definir'
                              : formatMoney(valor),
                          onTap: () => _editarPresupuesto(valor),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Gasto>>(
                stream: _gastos,
                builder: (context, gastos) => _Resumen(gastos: gastos.data),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.nombre, required this.correo});

  final String? nombre;
  final String? correo;

  /// "David Valencia" → "DV". Sin nombre, la inicial del correo.
  String get _iniciales {
    final palabras = (nombre ?? '')
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .take(2);
    if (palabras.isNotEmpty) {
      return palabras.map((p) => p[0].toUpperCase()).join();
    }
    final correo = this.correo;
    return correo == null || correo.isEmpty ? '?' : correo[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: kPrimary,
          ),
          child: Text(
            _iniciales,
            style: const TextStyle(
              color: kBackground,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          nombre ?? 'Sin nombre',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: kTextPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (correo != null) ...[
          const SizedBox(height: 4),
          Text(
            correo!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: kTextSecondary, fontSize: 14),
          ),
        ],
      ],
    );
  }
}

/// Cifras de todos los gastos registrados y la categoría del mes.
class _Resumen extends StatelessWidget {
  const _Resumen({required this.gastos});

  /// null mientras se cargan.
  final List<Gasto>? gastos;

  @override
  Widget build(BuildContext context) {
    final gastos = this.gastos;
    final principal = gastos == null
        ? null
        : totalesPorCategoria(
            gastosDelPeriodo(gastos, Periodo.mes, DateTime.now()),
          ).firstOrNull;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tu resumen',
            style: TextStyle(
              color: kTextPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          if (gastos == null)
            const Center(child: CircularProgressIndicator(color: kPrimary))
          else ...[
            _Dato(etiqueta: 'Gastos registrados', valor: '${gastos.length}'),
            _Dato(
              etiqueta: 'Total registrado',
              valor: formatMoney(totalDe(gastos)),
            ),
            _Dato(
              etiqueta: 'Categoría principal del mes',
              valor: principal == null
                  ? 'Sin gastos'
                  : '${principal.categoria.nombre} · '
                        '${formatMoney(principal.total)}',
            ),
          ],
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              etiqueta,
              style: const TextStyle(color: kTextSecondary, fontSize: 14),
            ),
          ),
          Text(
            valor,
            style: const TextStyle(
              color: kTextPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cambia el nombre de la cuenta. Espera a Firebase Auth, que sí necesita
/// conexión, y cierra con `true` al guardar.
class _NombreSheet extends StatefulWidget {
  const _NombreSheet();

  @override
  State<_NombreSheet> createState() => _NombreSheetState();
}

class _NombreSheetState extends State<_NombreSheet> {
  late final TextEditingController _ctrl = TextEditingController(
    text: AuthService.nombre ?? '',
  );
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  bool get _puedeGuardar {
    final texto = _ctrl.text.trim();
    return !_guardando && texto.isNotEmpty && texto != AuthService.nombre;
  }

  Future<void> _guardar() async {
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await AuthService.guardarNombre(_ctrl.text);
      if (mounted) Navigator.pop(context, true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _error = mensajeDeError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSheetLayout(
      title: 'Cambiar nombre',
      children: [
        TextField(
          controller: _ctrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          maxLength: 40,
          style: const TextStyle(color: kTextPrimary, fontSize: 16),
          cursorColor: kPrimary,
          onSubmitted: (_) => _puedeGuardar ? _guardar() : null,
          decoration: appInputDecoration(
            hint: 'Tu nombre',
            icon: Icons.person_outline_rounded,
          ).copyWith(counterText: '', errorText: _error),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: _guardando ? 'Guardando…' : 'Guardar',
          onPressed: _puedeGuardar ? _guardar : null,
        ),
      ],
    );
  }
}

/// Cambia el presupuesto mensual. Como los gastos, no espera a Firestore: el
/// tablero lo muestra al instante desde la caché.
class _PresupuestoSheet extends StatefulWidget {
  const _PresupuestoSheet({required this.actual});

  final double? actual;

  @override
  State<_PresupuestoSheet> createState() => _PresupuestoSheetState();
}

class _PresupuestoSheetState extends State<_PresupuestoSheet> {
  late final TextEditingController _ctrl = TextEditingController(
    text: widget.actual == null
        ? ''
        : formatThousands(widget.actual!.round().toString()),
  );

  double? get _monto => parseMonto(_ctrl.text);

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _guardar() {
    unawaited(PerfilService.guardarPresupuesto(_monto!));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final monto = _monto;
    return AppSheetLayout(
      title: 'Presupuesto mensual',
      children: [
        const Text(
          'Cuánto quieres gastar al mes. En el tablero verás cuánto te queda.',
          style: TextStyle(color: kTextSecondary, fontSize: 14, height: 1.4),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsFormatter()],
          style: const TextStyle(
            color: kTextPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
          cursorColor: kPrimary,
          decoration: appInputDecoration(hint: '0', prefix: '\$ '),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'Guardar',
          onPressed: monto == null || monto == widget.actual ? null : _guardar,
        ),
      ],
    );
  }
}
