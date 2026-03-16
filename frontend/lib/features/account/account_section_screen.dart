import 'package:flutter/material.dart';

class AccountSectionScreen extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? description;
  final List<String> items;

  const AccountSectionScreen({
    super.key,
    required this.title,
    this.subtitle,
    this.description,
    this.items = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
        children: [
          if (subtitle != null && subtitle!.trim().isNotEmpty)
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          if (description != null && description!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(description!),
          ],
          if (items.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...items.map(
              (item) => Card(
                child: ListTile(
                  title: Text(item),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
