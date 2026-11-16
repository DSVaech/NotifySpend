import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_application_1/Common/AppColors.dart';
import 'package:flutter_application_1/Common/AppWidgets.dart';
import 'package:flutter_application_1/Common/AuthService.dart';
import 'package:flutter_application_1/Common/Routers.dart';

/// Ajustes: seguridad (PIN y contraseña), cierre de sesión y versión.
class SettingPage extends StatelessWidget {
  const SettingPage({super.key});

  /// Se actualiza a mano junto con `version` en pubspec.yaml.
  static const String _version = '1.0.0';

  void _avisar(BuildContext context, String mensaje) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _cambiarPin(BuildContext context) async {
    final cambiado = await context.push<bool>(ROUTE_CAMBIAR_PIN);
    if (cambiado == true && context.mounted) {
      _avisar(context, 'Tu PIN se actualizó.');
    }
  }

  Future<void> _cambiarContrasena(BuildContext context) async {
    final correo = AuthService.correo;
    if (correo == null) return;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cambiar contraseña?'),
        content: Text(
          'Te enviaremos un enlace a $correo para que elijas una nueva '
          'contraseña.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enviar enlace'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;
    try {
      await AuthService.enviarCambioDeContrasena();
      if (context.mounted) {
        _avisar(context, 'Listo. Revisa tu correo (y la carpeta de spam).');
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) _avisar(context, mensajeDeError(e));
    }
  }

  Future<void> _cerrarSesion(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text(
          'Se borrará tu PIN de este dispositivo. '
          'Tus gastos y tu presupuesto siguen guardados en tu cuenta.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: kError),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    // El router escucha la sesión y lleva solo a la pantalla de cuenta.
    if (confirmado == true) await AuthService.salir();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: Container(
        decoration: kScreenBackground,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              AppTopBar(
                title: 'Ajustes',
                onBack: () =>
                    context.canPop() ? context.pop() : context.go(ROUTE_HOME),
              ),
              const _Seccion('Seguridad'),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    AppOptionTile(
                      icon: Icons.pin_outlined,
                      title: 'Cambiar PIN',
                      subtitle: 'El PIN con el que desbloqueas la app',
                      onTap: () => _cambiarPin(context),
                    ),
                    kOptionDivider,
                    AppOptionTile(
                      icon: Icons.key_outlined,
                      title: 'Cambiar contraseña',
                      subtitle: 'Te enviamos un enlace a tu correo',
                      onTap: () => _cambiarContrasena(context),
                    ),
                  ],
                ),
              ),
              const _Seccion('Cuenta'),
              AppCard(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: AppOptionTile(
                  icon: Icons.logout_rounded,
                  title: 'Cerrar sesión',
                  subtitle: AuthService.correo,
                  destructive: true,
                  onTap: () => _cerrarSesion(context),
                ),
              ),
              const _Seccion('Acerca de'),
              const AppCard(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: AppOptionTile(
                  icon: Icons.info_outline_rounded,
                  title: 'NotifySpend',
                  subtitle: 'Versión $_version',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion(this.titulo);

  final String titulo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 28, 4, 10),
      child: Text(
        titulo.toUpperCase(),
        style: const TextStyle(
          color: kTextSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
