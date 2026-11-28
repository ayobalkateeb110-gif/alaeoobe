import 'package:flutter/material.dart';
import '../core/config.dart';
import '../services/remote_service.dart';

class AppText extends StatelessWidget {
  final String text;
  final double size;
  final FontWeight weight;
  final Color? color;
  final int? maxLines;
  final TextOverflow? overflow;

  const AppText(
    this.text, {
    super.key,
    this.size = 14,
    this.weight = FontWeight.w500,
    this.color,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) => Text(
        text,
        maxLines: maxLines,
        overflow: overflow,
        style: TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: 1.45,
        ),
      );
}

class Panel extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final double radius;
  final EdgeInsets padding;

  const Panel({
    super.key,
    required this.child,
    this.onTap,
    this.gradient,
    this.radius = 20,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: gradient == null ? AppColors.card : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(radius),
            border: gradient == null ? Border.all(color: AppColors.line) : null,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      );
}

class PageScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;
  final ScrollController? controller;

  const PageScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.controller,
  });

  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            AppText(title, size: 28, weight: FontWeight.w800),
            AppText(subtitle, color: AppColors.dim),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      );
}

Widget gap([double height = 12]) => SizedBox(height: height);

InputDecoration appInputDecoration(
  String hint, {
  Widget? prefixIcon,
  Widget? suffixIcon,
}) =>
    InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    );

class PriceTag extends StatelessWidget {
  final double usd;
  const PriceTag({super.key, required this.usd});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: RemoteService.instance,
        builder: (_, __) => Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AppText(
              '\$${fmtUsd(usd)}',
              size: 18,
              weight: FontWeight.w800,
              color: AppColors.hot,
            ),
            AppText(
              formatSyp(usd, RemoteService.instance.rate),
              size: 11,
              color: AppColors.dim,
            ),
          ],
        ),
      );
}
