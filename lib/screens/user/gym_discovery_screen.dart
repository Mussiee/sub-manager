import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gym_subscription_app/providers/gym_provider.dart';
import 'package:gym_subscription_app/screens/user/gym_detail_screen.dart';
import 'package:gym_subscription_app/widgets/gym_card.dart';
import 'package:gym_subscription_app/utils/constants.dart';

class GymDiscoveryScreen extends StatefulWidget {
  const GymDiscoveryScreen({super.key});

  @override
  State<GymDiscoveryScreen> createState() => _GymDiscoveryScreenState();
}

class _GymDiscoveryScreenState extends State<GymDiscoveryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Load all active gyms
    context.read<GymProvider>().loadAllActiveGyms();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final gymProvider = context.watch<GymProvider>();
    final gyms = _searchQuery.isEmpty
        ? gymProvider.gyms
        : gymProvider.searchGyms(_searchQuery);

    return Column(
      children: [
        // Search bar
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.white,
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search gyms by name or location...',
              prefixIcon: const Icon(Icons.search, color: AppColors.primaryColor),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppColors.backgroundColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
          ),
        ),

        // Gyms list
        Expanded(
          child: gyms.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _searchQuery.isNotEmpty
                            ? Icons.search_off
                            : Icons.fitness_center,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _searchQuery.isNotEmpty
                            ? 'No gyms found'
                            : 'No gyms available',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _searchQuery.isNotEmpty
                            ? 'Try a different search term'
                            : 'Check back later for new gyms',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    gymProvider.loadAllActiveGyms();
                  },
                  child: ListView(
                    padding: const EdgeInsets.only(top: 8, bottom: 16),
                    children: [
                      // Results count
                      if (_searchQuery.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Text(
                            '${gyms.length} ${gyms.length == 1 ? 'gym' : 'gyms'} found',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      // Gym cards
                      ...gyms.map((gym) {
                        return GymCard(
                          gym: gym,
                          onTap: () {
                            gymProvider.setSelectedGym(gym);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => GymDetailScreen(gym: gym),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

