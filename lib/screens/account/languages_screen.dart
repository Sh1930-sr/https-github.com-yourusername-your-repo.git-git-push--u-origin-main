import 'package:flutter/material.dart';
import '../../app_theme.dart';

class LanguagesScreen extends StatefulWidget {
  const LanguagesScreen({super.key});

  @override
  State<LanguagesScreen> createState() => _LanguagesScreenState();
}

class _LanguagesScreenState extends State<LanguagesScreen> {
  final List<String> _languages = [
    'English',
    'Hindi (हिन्दी)',
    'Telugu (తెలుగు)',
    'Bengali (বাংলা)',
    'Marathi (मराठी)',
    'Tamil (தமிழ்)',
    'Gujarati (ગુજરાતી)',
    'Kannada (ಕನ್ನಡ)',
    'Malayalam (മലയാളം)',
    'Punjabi (ਪੰਜਾਬੀ)',
    'Odia (ଓଡ଼ିଆ)',
    'Spanish',
    'French',
    'Arabic',
    'German'
  ];
  String _selectedLanguage = 'English';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Languages')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _languages.length,
        itemBuilder: (context, index) {
          final lang = _languages[index];
          final isSelected = lang == _selectedLanguage;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            color: kNavyMid,
            child: ListTile(
              title: Text(lang, style: const TextStyle(color: Colors.white)),
              trailing: isSelected ? const Icon(Icons.check_circle, color: kGold) : null,
              onTap: () {
                setState(() => _selectedLanguage = lang);
              },
            ),
          );
        },
      ),
    );
  }
}
