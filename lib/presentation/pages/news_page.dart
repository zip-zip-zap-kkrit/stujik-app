import 'package:flutter/material.dart';
import 'package:flutter_schedule/presentation/util/useful/section_placeholder.dart';

class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новости'), centerTitle: true),
      body: const SectionPlaceholder(
        icon: Icons.newspaper_outlined,
        title: 'Новостей пока нет',
        message: 'Здесь появится лента новостей колледжа.',
      ),
    );
  }
}
