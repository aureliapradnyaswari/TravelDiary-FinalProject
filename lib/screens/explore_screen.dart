import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final controller = TextEditingController();
  List<Map<String, dynamic>> results = [];
  bool loading = false;
  String message = 'Search for a city or destination.';
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> search() async {
    final name = controller.text.trim();
    if (name.length < 2) {
      setState(() => message = 'Enter at least two characters.');
      return;
    }
    setState(() {
      loading = true;
      results = [];
      message = '';
    });
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search',
          {'name': name, 'count': '10', 'language': 'en', 'format': 'json'});
      final request =
          await client.getUrl(uri).timeout(const Duration(seconds: 12));
      final response =
          await request.close().timeout(const Duration(seconds: 12));
      if (response.statusCode != 200)
        throw HttpException('HTTP ${response.statusCode}');
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 12));
      final data = jsonDecode(body) as Map<String, dynamic>;
      final found = (data['results'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();
      if (!mounted) return;
      setState(() {
        results = found;
        message = found.isEmpty ? 'No destinations found.' : '';
      });
    } catch (_) {
      if (mounted)
        setState(() =>
            message = 'Unable to connect. Check your internet and try again.');
    } finally {
      client.close(force: true);
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Explore Destination')),
      body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            TextField(
                controller: controller,
                enabled: !loading,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) {
                  if (!loading) search();
                },
                decoration: const InputDecoration(
                    labelText: 'City or destination',
                    prefixIcon: Icon(Icons.place_outlined))),
            const SizedBox(height: 12),
            ElevatedButton(
                onPressed: loading ? null : search,
                child: const Text('Find destinations')),
            const SizedBox(height: 12),
            if (loading) const LinearProgressIndicator(),
            if (message.isNotEmpty) Text(message),
            Expanded(
                child: ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (_, i) {
                      final r = results[i];
                      return Card(
                          child: ListTile(
                              leading: const Icon(Icons.public),
                              title: Text('${r['name'] ?? ''}'),
                              subtitle: Text(
                                  '${r['admin1'] ?? ''} • ${r['country'] ?? ''}\n${r['latitude']}, ${r['longitude']}'),
                              isThreeLine: true));
                    })),
            const Text('Location data: Open-Meteo / GeoNames',
                textAlign: TextAlign.center),
          ])));
}
