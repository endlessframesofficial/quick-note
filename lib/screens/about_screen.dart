import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset('assets/icon/app_icon.jpg', width: 80, height: 80),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Quick Note',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Version 1.0.0',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).disabledColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'About this app',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
             const Text(
              'Quick Note is a simple, offline-first application designed to help you capture your thoughts and tasks quickly. '
              'It features a clean interface, dark mode support, and local storage to keep your data private and secure.',
            ),
            const SizedBox(height: 32),
            Text(
              'Privacy Policy',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            const Text(
              'This application does not collect any personal data. All your notes are stored locally on your device. '
              'No internet connection is required, and no data is sent to any servers.',
             ),
             const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
