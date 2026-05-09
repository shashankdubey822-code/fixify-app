import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../models/service_category.dart';
import '../models/service_provider.dart';
import '../providers/provider_provider.dart';
import 'provider_detail_screen.dart';

class ProviderListScreen extends ConsumerWidget {
  final ServiceCategory category;

  const ProviderListScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final providersAsync = ref.watch(providersByCategoryProvider(category.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(category.name),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.tune)),
        ],
      ),
      body: providersAsync.when(
        data: (providers) {
          if (providers.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: providers.length,
            itemBuilder: (context, index) {
              return _ProviderCard(provider: providers[index]);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error loading providers: $e')),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_outlined, size: 80, color: FixifyTheme.textSecondary.withOpacity(0.3)),
          const SizedBox(height: 16),
          const Text(
            'No providers available yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: FixifyTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          const Text(
            'Check back soon or try another category',
            style: TextStyle(color: FixifyTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  final ServiceProvider provider;

  const _ProviderCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProviderDetailScreen(provider: provider),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: provider.avatarColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      provider.imageInitial,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: provider.avatarColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            provider.name,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          if (provider.isVerified)
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(Icons.verified, size: 18, color: FixifyTheme.primary),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: FixifyTheme.warning),
                          const SizedBox(width: 4),
                          Text(
                            provider.rating.toString(),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            ' (${provider.reviewCount} reviews)',
                            style: const TextStyle(color: FixifyTheme.textSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(height: 1, color: FixifyTheme.divider),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: FixifyTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${provider.distanceKm} km away',
                      style: const TextStyle(color: FixifyTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      '₹${provider.pricePerHour.toInt()}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: FixifyTheme.primary),
                    ),
                    const Text(
                      '/hr',
                      style: TextStyle(color: FixifyTheme.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
