import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../calibration_store.dart';
import '../destinations_view_model.dart';
import '../widgets/flag_image.dart';
import 'bucket_list_screen.dart';

class DestinationScreen extends StatefulWidget {
  const DestinationScreen({super.key});

  @override
  State<DestinationScreen> createState() => _DestinationScreenState();
}

class _DestinationScreenState extends State<DestinationScreen> {
  late final DestinationsViewModel viewModel;

  // Task 3
  StreamSubscription<AccelerometerEvent>? _shakeSub;
  List<double> _offsets = [0, 0, 0];
  static const double _shakeThreshold = 8.0;
  DateTime _lastShake = DateTime.fromMillisecondsSinceEpoch(0);
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    viewModel = DestinationsViewModel();
    viewModel.load();

    _loadOffsets();
    _shakeSub = accelerometerEventStream().listen(
      _onAccelerometer,
      onError: (e) => debugPrint('No accelerometer: $e'),
    );
  }

  @override
  void dispose() {
    _shakeSub?.cancel(); // before super.dispose()
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _loadOffsets() async {
    final saved = await CalibrationStore.load();
    if (!mounted) return;
    _offsets = saved;
  }

  void _onAccelerometer(AccelerometerEvent e) {
    final x = e.x - _offsets[0];
    final y = e.y - _offsets[1];
    final z = e.z - _offsets[2];
    final force = sqrt(x * x + y * y + z * z); // ~9.81 when still, any pose

    if ((force - 9.81).abs() <= _shakeThreshold) return; // not a shake

    final now = DateTime.now();
    if (now.difference(_lastShake) < const Duration(seconds: 1)) return;
    _lastShake = now;

    if (!mounted || _dialogOpen) return;
    if (ModalRoute.of(context)?.isCurrent != true) return; // another screen on top
    if (viewModel.destinations.isEmpty) return; // nothing loaded yet

    _showSurprise();
  }

  Future<void> _showSurprise() async {
    final d =
    viewModel.destinations[Random().nextInt(viewModel.destinations.length)];

    _dialogOpen = true;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Surprise!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FlagImage(url: d.flagUrl, width: 80),
            const SizedBox(height: 12),
            Text(d.name, style: Theme.of(dialogContext).textTheme.titleMedium),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Shake again'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!viewModel.favoriteNames.contains(d.name)) {
                viewModel.toggleFavorite(d.name);
              }
              Navigator.pop(dialogContext);
            },
            child: const Text('Save to Bucket List'),
          ),
        ],
      ),
    );
    _dialogOpen = false; // runs after the dialog closes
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
                onPressed: () async {
                  await context.push('/profile');
                  _loadOffsets(); // they may have recalibrated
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
                icon: const Icon(Icons.local_cafe),
                tooltip: 'Cafes Near You',
                onPressed: () {
                  context.push('/cafes');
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
              final isFav = viewModel.favoriteNames.contains(destination.name);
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
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(isFav), // new key = new child, so it animates
                        color: isFav ? theme.colorScheme.primary : Colors.grey,
                      ),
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