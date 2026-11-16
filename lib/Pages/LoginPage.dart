import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_application_1/Common/AppColors.dart';
import 'package:flutter_application_1/Common/AppWidgets.dart';
import 'package:flutter_application_1/Common/AuthService.dart';
import 'package:flutter_application_1/Common/Routers.dart';

/// Pantalla de bloqueo: la app se abre aquí y se desbloquea con el PIN.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final nombre = AuthService.nombre;
    return Scaffold(
      backgroundColor: kBackground,
      body: Container(
        decoration: kScreenBackground,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const SizedBox(height: 72),
                const AppLogo(),
                const SizedBox(height: 20),
                const Text(
                  'NotifySpend',
                  style: TextStyle(
                    color: kTextPrimary,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Tus gastos, claros y al día.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: kTextSecondary,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const Spacer(),
                const CircleIcon(Icons.lock_outline_rounded, size: 96),
                const SizedBox(height: 20),
                Text(
                  nombre == null ? 'Hola de nuevo' : 'Hola de nuevo, $nombre',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: kTextPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ingresa tu PIN para ver tus gastos',
                  style: TextStyle(color: kTextSecondary, fontSize: 14),
                ),
                const Spacer(),
                PrimaryButton(
                  label: 'Desbloquear con PIN',
                  onPressed: () => context.push(ROUTE_PIN),
                ),
                const SizedBox(height: 18),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: kPrimary,
                      size: 14,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Protegido con PIN · sincronizado con tu cuenta',
                      style: TextStyle(color: kTextSecondary, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
