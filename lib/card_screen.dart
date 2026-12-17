import 'package:flutter/material.dart';

import 'biz_card.dart';
import 'form_screen.dart';

/// מסך הצגת כרטיס ביקור אחד.
class CardScreen extends StatelessWidget {
  const CardScreen({super.key, required this.card});

  final BizCard card;

  @override
  Widget build(BuildContext context) {
    final initial = card.name.isEmpty ? '?' : card.name.characters.first;
    return Scaffold(
      appBar: AppBar(
        title: const Text('כרטיס ביקור'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'עריכה',
            // TODO 8: לנווט ל-FormScreen(editing: card) עם Navigator.pushReplacement
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => FormScreen(editing: card)),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: CircleAvatar(
                        radius: 36,
                        child: Text(initial, style: const TextStyle(fontSize: 28)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      card.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (card.job.isNotEmpty)
                      Text(
                        card.job,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    const Divider(height: 32),
                    _InfoRow(icon: Icons.phone, text: card.phone),
                    _InfoRow(icon: Icons.language, text: card.site),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(text.isEmpty ? '—' : text),
    );
  }
}
