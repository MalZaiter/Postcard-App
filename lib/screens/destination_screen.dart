import 'package:flutter/material.dart';

import '../widgets/flag_image.dart';
import 'bucket_list_screen.dart';
import '../destinations_view_model.dart';

import 'package:go_router/go_router.dart';

class DestinationScreen extends StatefulWidget {
  const DestinationScreen({super.key});

  @override
  State<DestinationScreen> createState() => _DestinationScreenState();
}

class _DestinationScreenState extends State<DestinationScreen> {
  late final DestinationsViewModel viewModel;

  @override
  void initState() {
    super.initState();
    //_initialize();
    viewModel = DestinationsViewModel();
    viewModel.load();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Explore Destinations'),
            centerTitle: true,
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.person),
                tooltip: 'My Profile',
                onPressed: () {
                  context.push('/profile');
                },
              ),
              IconButton(
                icon: const Icon(Icons.groups),
                tooltip: 'My Buddies',
                onPressed: () {
                  context.push('/buddies');
                },
              ),
              IconButton(
                icon: const Icon(Icons.bookmark),
                tooltip: 'My Bucket List',
                onPressed: () {
                  final savedDestinations = viewModel.destinations
                      .where((d) => viewModel.favoriteNames.contains(d.name))
                      .toList();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BucketListScreen(
                        savedDestinations: savedDestinations,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          body: viewModel.destinations.isNotEmpty
              ? ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: viewModel.destinations.length,
                  itemBuilder: (context, index) {
                    final destination = viewModel.destinations[index];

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
                        onTap: () {
                          context.push(
                            '/country/${Uri.encodeComponent(destination.name)}',
                          );
                        },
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
                        trailing: IconButton(
                          icon: Icon(
                            viewModel.favoriteNames.contains(destination.name)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color:
                                viewModel.favoriteNames.contains(
                                  destination.name,
                                )
                                ? theme.colorScheme.primary
                                : Colors.grey,
                          ),
                          onPressed: () {
                            viewModel.toggleFavorite(destination.name);
                          },
                        ),
                      ),
                    );
                  },
                )
              : viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : viewModel.errorMessage != null
              ? Center(child: Text(viewModel.errorMessage!))
              : const Center(child: Text('No destinations found yet ✈️')),
        );
      },
    );
  }
}
