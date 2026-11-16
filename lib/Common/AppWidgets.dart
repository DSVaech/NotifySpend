import 'package:flutter/material.dart';
import 'package:flutter_application_1/Common/AppColors.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: kPrimary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.notifications_none_rounded, color: kBackground, size: 36),
          Padding(
            padding: EdgeInsets.only(bottom: 3),
            child: Text(
              '\$',
              style: TextStyle(
                color: kBackground,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ícono dentro de un círculo azul pizarra, usado como encabezado de pantallas.
class CircleIcon extends StatelessWidget {
  const CircleIcon(this.icon, {super.key, this.size = 56});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: kPrimarySurface,
        border: Border.all(color: kPrimary.withValues(alpha: 0.45)),
      ),
      child: Icon(icon, color: kPrimary, size: size * 0.45),
    );
  }
}

/// Estilo de los campos de texto: fondo oscuro y borde verde al enfocar.
InputDecoration appInputDecoration({
  String? hint,
  String? prefix,
  IconData? icon,
}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(color: kTextSecondary),
    prefixText: prefix,
    prefixStyle: const TextStyle(
      color: kPrimary,
      fontSize: 22,
      fontWeight: FontWeight.w700,
    ),
    prefixIcon: icon == null ? null : Icon(icon, color: kTextSecondary),
    filled: true,
    fillColor: kButtonBackground,
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    enabledBorder: border(kButtonBorder),
    focusedBorder: border(kPrimary),
    errorBorder: border(kError),
    focusedErrorBorder: border(kError),
    errorStyle: const TextStyle(color: kError),
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: kBackground,
          disabledBackgroundColor: kButtonBorder,
          disabledForegroundColor: kTextSecondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: kButtonBackground,
          foregroundColor: kTextPrimary,
          side: const BorderSide(color: kButtonBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      ),
    );
  }
}

/// Botón redondo con ícono, como el candado del tablero o el engrane del
/// perfil.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kButtonBackground,
      shape: const CircleBorder(side: BorderSide(color: kButtonBorder)),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, color: kTextPrimary, size: 22),
      ),
    );
  }
}

/// Tarjeta blanca de las pantallas con datos. Es un `Material` para que el
/// efecto al tocar una fila se vea dentro de ella.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kButtonBackground.withValues(alpha: 0.85),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: kButtonBorder),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Encabezado de las pantallas secundarias: volver, título y una acción.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    required this.title,
    required this.onBack,
    this.action,
  });

  final String title;
  final VoidCallback onBack;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Volver',
          onPressed: onBack,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: kTextPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        ?action,
      ],
    );
  }
}

/// Fila de una tarjeta de opciones: ícono, título, detalle y flecha si se
/// puede tocar.
class AppOptionTile extends StatelessWidget {
  const AppOptionTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  /// En rojo, para acciones como cerrar sesión.
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? kError : kPrimary;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: destructive ? kError.withValues(alpha: 0.1) : kPrimarySurface,
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: destructive ? kError : kTextPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: const TextStyle(color: kTextSecondary, fontSize: 13),
            ),
      trailing: onTap == null || destructive
          ? null
          : const Icon(Icons.chevron_right_rounded, color: kTextSecondary),
    );
  }
}

/// Línea entre filas de [AppOptionTile], alineada con el texto.
const Widget kOptionDivider =
    Divider(height: 1, indent: 72, endIndent: 16, color: kButtonBorder);

/// Abre una hoja inferior con el estilo de la app (la misma de los gastos).
Future<T?> mostrarAppSheet<T>(BuildContext context, Widget sheet) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => sheet,
  );
}

/// Contenido de una hoja inferior: agarradera, título y el formulario. Sube
/// con el teclado.
class AppSheetLayout extends StatelessWidget {
  const AppSheetLayout({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: kButtonBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                color: kTextPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}
