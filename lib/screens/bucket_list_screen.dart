import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../widgets/flag_image.dart';

class BucketListScreen extends StatelessWidget {
  final List<Destination> savedDestinations;

  const BucketListScreen({super.key, required this.savedDestinations});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bucket List'),
        centerTitle: true,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: savedDestinations.isEmpty
          ? const Center(child: Text('You have no saved destinations yet!'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: savedDestinations.length,
              itemBuilder: (context, index) {
                final destination = savedDestinations[index];

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    leading: FlagImage(url: destination.flagUrl, width: 50),
                    title: Text(
                      destination.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${destination.capital} • ${destination.region}\n'
                        'Population: ${destination.population}',
                      ),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}
