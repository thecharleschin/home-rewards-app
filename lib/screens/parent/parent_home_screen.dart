import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/child.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';

/// Parent home screen - main dashboard
class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle()),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.signOut();
            },
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.card_giftcard),
            label: 'Rewards',
          ),
          NavigationDestination(
            icon: Icon(Icons.approval),
            label: 'Requests',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'History',
          ),
        ],
      ),
    );
  }

  String _getTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Dashboard';
      case 1:
        return 'Rewards';
      case 2:
        return 'Requests';
      case 3:
        return 'History';
      default:
        return AppConstants.appName;
    }
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return _buildRewards();
      case 2:
        return _buildRequests();
      case 3:
        return _buildHistory();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    return StreamBuilder<List<Child>>(
      stream: _firestoreService.getChildren(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final children = snapshot.data ?? [];

        if (children.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.child_care, size: 80, color: AppColors.textSecondary),
                const SizedBox(height: 16),
                Text(
                  'No children added yet',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Use the authentication system to add children',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          itemCount: children.length,
          itemBuilder: (context, index) {
            final child = children[index];
            return _ChildCard(
              child: child,
              onAddPoints: () => _showAddPointsDialog(child),
              onSubtractPoints: () => _showSubtractPointsDialog(child),
            );
          },
        );
      },
    );
  }

  Widget _buildRewards() {
    return const Center(
      child: Text(
        'Rewards Management\n\nComing soon!\n\nYou can add this feature by creating\nreward CRUD screens.',
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildRequests() {
    return const Center(
      child: Text(
        'Redemption Requests\n\nComing soon!\n\nThis will show pending redemption\nrequests from children.',
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildHistory() {
    return const Center(
      child: Text(
        'Transaction History\n\nComing soon!\n\nThis will show all point\ntransactions.',
        textAlign: TextAlign.center,
      ),
    );
  }

  void _showAddPointsDialog(Child child) {
    final pointsController = TextEditingController();
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Points to ${child.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pointsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Points',
                hintText: 'Enter points to add',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Note',
                hintText: 'e.g., Cleaned room',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final points = int.tryParse(pointsController.text);
              if (points == null || points <= 0) {
                Helpers.showSnackBar(
                  context: context,
                  message: 'Please enter a valid number',
                  isError: true,
                );
                return;
              }

              final authProvider = context.read<AuthProvider>();
              try {
                await _firestoreService.addPoints(
                  childId: child.id,
                  points: points,
                  note: noteController.text.isEmpty
                      ? 'Points added'
                      : noteController.text,
                  parentId: authProvider.currentUser!.id,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  Helpers.showSnackBar(
                    context: context,
                    message: 'Points added successfully!',
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Helpers.showSnackBar(
                    context: context,
                    message: 'Failed to add points',
                    isError: true,
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showSubtractPointsDialog(Child child) {
    final pointsController = TextEditingController();
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Subtract Points from ${child.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pointsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Points',
                hintText: 'Enter points to subtract',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Note',
                hintText: 'e.g., Points adjustment',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final points = int.tryParse(pointsController.text);
              if (points == null || points <= 0) {
                Helpers.showSnackBar(
                  context: context,
                  message: 'Please enter a valid number',
                  isError: true,
                );
                return;
              }

              final authProvider = context.read<AuthProvider>();
              try {
                await _firestoreService.subtractPoints(
                  childId: child.id,
                  points: points,
                  note: noteController.text.isEmpty
                      ? 'Points subtracted'
                      : noteController.text,
                  parentId: authProvider.currentUser!.id,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  Helpers.showSnackBar(
                    context: context,
                    message: 'Points subtracted successfully!',
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Helpers.showSnackBar(
                    context: context,
                    message: e.toString(),
                    isError: true,
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Subtract'),
          ),
        ],
      ),
    );
  }
}

class _ChildCard extends StatelessWidget {
  final Child child;
  final VoidCallback onAddPoints;
  final VoidCallback onSubtractPoints;

  const _ChildCard({
    required this.child,
    required this.onAddPoints,
    required this.onSubtractPoints,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primary.withOpacity(0.2),
                  child: Text(
                    child.name[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Helpers.formatPoints(child.points),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onAddPoints,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Points'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onSubtractPoints,
                    icon: const Icon(Icons.remove),
                    label: const Text('Subtract'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
