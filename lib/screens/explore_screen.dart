import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/glass_container.dart';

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
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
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
      if (mounted) {
        setState(() =>
            message = 'Unable to connect. Check your internet and try again.');
      }
    } finally {
      client.close(force: true);
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<TravelColorTokens>();

    return Scaffold(
      appBar: AppBar(title: const Text('Explore Destination')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          children: [
            GlassContainer(
              borderRadius: 20,
              padding: const EdgeInsets.all(6),
              child: TextField(
                controller: controller,
                enabled: !loading,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) {
                  if (!loading) search();
                },
                decoration: const InputDecoration(
                  labelText: 'City or destination',
                  prefixIcon: Icon(Icons.place_outlined),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [
                      tokens?.victoria ?? const Color(0xFF4A4F9E),
                      tokens?.steelBlue ?? const Color(0xFF4F7ABB),
                    ],
                  ),
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    disabledForegroundColor: Colors.white70,
                    shadowColor: Colors.transparent,
                  ),
                  onPressed: loading ? null : search,
                  child: const Text('Find destinations'),
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (loading)
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  color: tokens?.trinidad ?? const Color(0xFFE14F08),
                ),
              ),
            if (message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  message,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (_, i) {
                  final r = results[i];
                  final badgeColor = tokens?.accentForIndex(i) ??
                      const Color(0xFF4F7ABB);
                  final placeLine = [r['admin1'], r['country']]
                      .where((v) => v != null && '$v'.trim().isNotEmpty)
                      .join(' • ');
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(Icons.public_rounded, color: badgeColor),
                      ),
                      title: Text(
                        '${r['name'] ?? ''}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${placeLine.isEmpty ? '-' : placeLine}\n${r['latitude']}, ${r['longitude']}',
                        ),
                      ),
                      isThreeLine: true,
                    ),
                  );
                },
              ),
            ),
            Text(
              'Location data: Open-Meteo / GeoNames',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}