import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../services/firebase_items_service.dart';
import '../services/firebase_auth_service.dart';
import 'login_screen.dart';
import 'add_item_screen.dart';
import 'subscription_screen.dart'; // Import the subscription screen

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseItemsService _itemsService = FirebaseItemsService();
  final FirebaseAuthService _authService = FirebaseAuthService();

  String _userName = '';
  String _userEmail = '';
  String _userCampus = '';
  String _userPhone = '';
  String _currentPlan = 'free'; // Add plan variable
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = _authService.currentUser;
      if (user != null) {
        final userData = await _authService.getUserData(user.uid);
        if (userData != null) {
          // Get user's current plan
          final plan = await _authService.getUserPlan(user.uid);

          setState(() {
            _userName = userData['name'] ?? 'User';
            _userEmail = userData['email'] ?? '';
            _userCampus = userData['campus'] ?? '';
            _userPhone = userData['phone'] ?? '';
            _currentPlan = plan; // Set the plan
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error loading user data: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _upgradePlan() async {
    // Navigate to subscription screen
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SubscriptionScreen()),
    );

    // Reload user data to reflect any plan changes
    await _loadUserData();
  }

  // Rest of your existing methods remain the same...
  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text('Logout', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await _authService.signOut();

      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: const Text(
          'Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4A9FE5)),
            )
          : SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                children: [
                  // Profile Info
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: const Color(0xFF4A9FE5),
                        child: Text(
                          _userName.isNotEmpty
                              ? _userName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _userEmail,
                        style: TextStyle(color: Colors.grey[400], fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _userCampus,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),

                      // ADDED: Current Plan Display
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: _currentPlan == 'premium'
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFF4A9FE5),
                                    Color(0xFF2C4A5C),
                                  ],
                                )
                              : null,
                          color: _currentPlan == 'free'
                              ? const Color(0xFF2C2C2C)
                              : null,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _currentPlan == 'premium'
                                ? const Color(0xFF4A9FE5)
                                : Colors.grey[700]!,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _currentPlan == 'premium'
                                  ? Icons.star
                                  : Icons.person_outline,
                              color: _currentPlan == 'premium'
                                  ? Colors.amber
                                  : Colors.grey[400],
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _currentPlan == 'premium'
                                  ? 'Premium Plan'
                                  : 'Free Plan',
                              style: TextStyle(
                                color: _currentPlan == 'premium'
                                    ? Colors.white
                                    : Colors.grey[300],
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            if (_currentPlan == 'premium')
                              const Padding(
                                padding: EdgeInsets.only(left: 6),
                                child: Icon(
                                  Icons.verified,
                                  color: Colors.green,
                                  size: 16,
                                ),
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 4),
                      TextButton(
                        onPressed: _upgradePlan,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF4A9FE5),
                          padding: EdgeInsets.zero,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _currentPlan == 'free'
                                  ? 'Upgrade to Premium'
                                  : 'Manage Subscription',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              _currentPlan == 'free'
                                  ? Icons.arrow_forward
                                  : Icons.settings,
                              size: 16,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2C2C2C),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.phone,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _userPhone,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // ADDED: Plan Features Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2C2C2C),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[800]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Plan Features',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Plan Features List
                        _buildFeatureItem(
                          'Item Posts',
                          _currentPlan == 'free' ? '5/month' : 'Unlimited',
                          _currentPlan == 'premium',
                        ),
                        _buildFeatureItem(
                          'WhatsApp Contact',
                          _currentPlan == 'free' ? 'Limited' : 'Enabled',
                          _currentPlan == 'premium',
                        ),
                        _buildFeatureItem(
                          'Priority Support',
                          _currentPlan == 'free' ? 'Basic' : 'Priority',
                          _currentPlan == 'premium',
                        ),
                        _buildFeatureItem(
                          'Ad-Free Experience',
                          _currentPlan == 'free' ? 'No' : 'Yes',
                          _currentPlan == 'premium',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // My Items Section with StreamBuilder
                  if (user != null)
                    StreamBuilder<List<Item>>(
                      stream: _itemsService.getUserItems(user.uid),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Error: ${snapshot.error}',
                              style: const TextStyle(color: Colors.red),
                            ),
                          );
                        }

                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF4A9FE5),
                            ),
                          );
                        }

                        final myItems = snapshot.data ?? [];

                        return Column(
                          children: [
                            // Stats - MODIFIED to include plan info
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildStatBox(
                                  myItems.length.toString(),
                                  'Items Posted',
                                ),
                                _buildStatBox(
                                  _userCampus.split(' ').isNotEmpty
                                      ? _userCampus.split(' ')[0]
                                      : 'Campus',
                                  'Campus',
                                ),
                                _buildStatBox(
                                  _currentPlan == 'premium'
                                      ? 'Premium'
                                      : 'Free',
                                  'Plan',
                                  isPlan: true,
                                ),
                              ],
                            ),

                            const SizedBox(height: 24),

                            // Section Header with plan reminder
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'My Items',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${myItems.length} items',
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                if (_currentPlan == 'free' &&
                                    myItems.length >= 5)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      'You\'ve reached your free limit (5 items). Upgrade to post more!',
                                      style: const TextStyle(
                                        color: Colors.amber,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // Item cards (rest of your existing code remains the same)
                            if (myItems.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(40),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2C2C2C),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey[800]!),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.inventory_2_outlined,
                                      size: 64,
                                      color: Colors.grey[600],
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No items yet',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 18,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Tap the + button to post your first item!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              for (var item in myItems) _buildItemCard(item),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _currentPlan == 'free'
            ? Colors.grey[700]
            : const Color(0xFFFFB84D),
        onPressed: () async {
          if (_currentPlan == 'free') {
            // Check if user has reached free limit
            final user = _authService.currentUser;
            if (user != null) {
              final myItems = await _itemsService.getUserItems(user.uid).first;
              if (myItems.length >= 5) {
                // Show upgrade prompt
                final upgrade = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: const Color(0xFF2C2C2C),
                    title: const Text(
                      'Limit Reached',
                      style: TextStyle(color: Colors.white),
                    ),
                    content: const Text(
                      'Free users can only post 5 items. Upgrade to Premium to post unlimited items!',
                      style: TextStyle(color: Colors.grey),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4A9FE5),
                        ),
                        child: const Text('Upgrade Now'),
                      ),
                    ],
                  ),
                );

                if (upgrade == true) {
                  await _upgradePlan();
                  return;
                }
              }
            }
          }
          await _navigateToAddItem();
        },
        child: Icon(
          Icons.add,
          color: _currentPlan == 'free' ? Colors.grey[400] : Colors.white,
        ),
      ),
    );
  }

  // ADDED: Feature item widget for plan features section
  Widget _buildFeatureItem(String feature, String value, bool isEnabled) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(
            isEnabled ? Icons.check_circle : Icons.remove,
            color: isEnabled ? const Color(0xFF4A9FE5) : Colors.grey[600],
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              feature,
              style: TextStyle(
                color: isEnabled ? Colors.white : Colors.grey[400],
                fontSize: 14,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isEnabled ? const Color(0xFF4A9FE5) : Colors.grey[500],
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // MODIFIED: Added isPlan parameter
  Widget _buildStatBox(String number, String label, {bool isPlan = false}) {
    return Container(
      width: 100,
      height: 70,
      decoration: BoxDecoration(
        color: isPlan && number == 'Premium'
            ? const Color(0xFF2C4A5C).withOpacity(0.5)
            : const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(12),
        border: isPlan && number == 'Premium'
            ? Border.all(color: const Color(0xFF4A9FE5), width: 1.5)
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            number,
            style: TextStyle(
              color: isPlan && number == 'Premium'
                  ? const Color(0xFF4A9FE5)
                  : Colors.white,
              fontSize: isPlan ? 16 : 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isPlan && number == 'Premium'
                  ? const Color(0xFF4A9FE5)
                  : Colors.grey,
              fontSize: isPlan ? 11 : 13,
            ),
          ),
        ],
      ),
    );
  }

  // Your existing _buildItemCard, _deleteItem, _navigateToAddItem,
  // _updateItemStatus, _getTimeAgo, _getStatusColor, _getCategoryIcon methods
  // remain exactly as they are in your original code...

  Future<void> _navigateToAddItem() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddItemScreen()),
    );
  }

  Widget _buildItemCard(Item item) {
    // Your existing _buildItemCard implementation
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2C),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: item.imagePath != null && item.imagePath!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        child: Image.network(
                          item.imagePath!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: CircularProgressIndicator(
                                value:
                                    loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                    : null,
                                color: const Color(0xFF4A9FE5),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Icon(
                                _getCategoryIcon(item.category),
                                size: 50,
                                color: Colors.grey[600],
                              ),
                            );
                          },
                        ),
                      )
                    : Center(
                        child: Icon(
                          _getCategoryIcon(item.category),
                          size: 50,
                          color: Colors.grey[600],
                        ),
                      ),
              ),
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(item.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert, color: Colors.white),
                      color: const Color(0xFF2C2C2C),
                      onSelected: (value) {
                        if (value == 'delete') {
                          _deleteItem(item);
                        } else {
                          _updateItemStatus(item, value);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'Available',
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Mark Available',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'Pending',
                          child: Row(
                            children: [
                              Icon(
                                Icons.pending,
                                color: Colors.orange,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Mark Pending',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'Completed',
                          child: Row(
                            children: [
                              Icon(
                                Icons.done_all,
                                color: Colors.blue,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Mark Completed',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: Colors.red, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Delete Item',
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Posted ${_getTimeAgo(item.createdAt)}',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  'Wants: ${item.wantedItem}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.condition,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      item.category,
                      style: TextStyle(color: Colors.grey[500], fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteItem(Item item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text('Delete Item', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to delete "${item.name}"?',
          style: const TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _itemsService.deleteItem(item.id, item.imagePath);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Item deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting item: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _updateItemStatus(Item item, String newStatus) async {
    try {
      await _itemsService.updateItemStatus(item.id, newStatus);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Item marked as $newStatus'),
            backgroundColor: _getStatusColor(newStatus),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating status: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} year${(difference.inDays / 365).floor() == 1 ? '' : 's'} ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} month${(difference.inDays / 30).floor() == 1 ? '' : 's'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Available':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Completed':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Electronics':
        return Icons.devices;
      case 'Books':
        return Icons.book;
      case 'Furniture':
        return Icons.chair;
      case 'Clothing':
        return Icons.checkroom;
      case 'Sports':
        return Icons.sports_basketball;
      case 'Kitchen':
        return Icons.kitchen;
      case 'Decor':
        return Icons.format_paint;
      default:
        return Icons.category;
    }
  }
}
