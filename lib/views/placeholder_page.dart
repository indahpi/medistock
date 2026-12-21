import 'package:flutter/material.dart';

import '../widgets/empty_state.dart';

/// Ganti widget ini dengan halaman nyata setelah modul anggota lain di-merge.
class PlaceholderPage extends StatelessWidget {
  final String title;
  final String message;
  final bool standalone;

  const PlaceholderPage({
    super.key,
    required this.title,
    this.message = 'Halaman ini sedang dikerjakan anggota kelompok.',
    this.standalone = false,
  });

  @override
  Widget build(BuildContext context) {
    final body = Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            EmptyState(message: message, icon: Icons.construction),
          ],
        ),
      ),
    );
    return standalone
        ? Scaffold(
            appBar: AppBar(title: Text(title)),
            body: body,
          )
        : body;
  }
}