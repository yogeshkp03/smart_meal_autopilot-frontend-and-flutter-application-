import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/backend_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _controller = TextEditingController();
  bool _isDetecting = false;

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final saved = await getSavedBaseUrl();
    _controller.text = saved ?? '';
    setState(() {});
  }

  Future<void> _save() async {
    final url = _controller.text.trim();
    if (url.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('backend_base_url');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cleared custom backend URL')));
      return;
    }
    await setSavedBaseUrl(url);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved backend URL')));
  }

  Future<void> _autoDetect() async {
    setState(() => _isDetecting = true);
    final found = await detectBackendUrl();
    setState(() => _isDetecting = false);
    if (found != null) {
      _controller.text = found;
      await setSavedBaseUrl(found);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Detected backend: $found')));
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not detect backend on common ports')));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Backend Base URL', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              decoration: const InputDecoration(hintText: 'http://10.0.2.2:8080 or http://192.168.x.x:8080'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton(onPressed: _isDetecting ? null : _autoDetect, child: _isDetecting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Auto-detect')),
                const SizedBox(width: 12),
                ElevatedButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Tip: leave empty to use platform default (Android emulator -> 10.0.2.2).'),
          ],
        ),
      ),
    );
  }
}
