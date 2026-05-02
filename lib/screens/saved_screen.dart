import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:valeti_app/config/theme.dart';
import 'package:valeti_app/controllers/property_controller.dart';
import 'package:valeti_app/models/property_model.dart';
import 'package:valeti_app/screens/property_details_screen.dart';
import 'package:valeti_app/utils/saved_plans_store.dart';
import 'package:valeti_app/utils/global_bottom_nav.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  int _selectedIndex = 2;
  Set<String> _savedIds = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = Provider.of<PropertyController>(context, listen: false);
      if (controller.properties.isEmpty && !controller.isLoading) {
        controller.loadProperties();
      }
    });
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final ids = await SavedPlansStore.getSavedIds();
    if (!mounted) return;
    setState(() {
      _savedIds = ids;
      _loading = false;
    });
  }

  Future<void> _remove(String id) async {
    await SavedPlansStore.remove(id);
    await _load();
  }

  void _onTabTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    final nav = Navigator.of(context);
    switch (index) {
      case 0:
        nav.pushNamedAndRemoveUntil('/home', (route) => false);
        break;
      case 1:
        nav.pushNamedAndRemoveUntil('/search', (route) => false);
        break;
      case 2:
        break;
      case 3:
        nav.pushNamedAndRemoveUntil('/notifications', (route) => false);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    final controller = Provider.of<PropertyController>(context);

    final savedProperties = controller.properties
        .where((p) => _savedIds.contains(p.id))
        .toList()
      ..sort((a, b) => a.title.compareTo(b.title));

    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        title: const Text('Saved plans'),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  )
                : _savedIds.isEmpty
                    ? _EmptySavedState(
                        onBrowse: () => Navigator.of(context)
                            .pushNamedAndRemoveUntil('/search', (r) => false),
                      )
                    : savedProperties.isEmpty
                        ? _EmptySavedState(
                            subtitle:
                                'Saved plans will appear here once they’re loaded. Try refreshing.',
                            onBrowse: () => Navigator.of(context)
                                .pushNamedAndRemoveUntil('/search', (r) => false),
                          )
                        : GridView.builder(
                            padding: EdgeInsets.only(
                              left: size.width * 0.06,
                              right: size.width * 0.06,
                              top: isPortrait
                                  ? size.height * 0.02
                                  : size.height * 0.015,
                              bottom: isPortrait
                                  ? size.height * 0.12
                                  : size.height * 0.08,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: isPortrait ? 2 : 3,
                              childAspectRatio: isPortrait ? 0.78 : 0.9,
                              mainAxisSpacing: isPortrait
                                  ? size.height * 0.02
                                  : size.height * 0.015,
                              crossAxisSpacing: size.width * 0.04,
                            ),
                            itemCount: savedProperties.length,
                            itemBuilder: (context, index) {
                              final property = savedProperties[index];
                              return _SavedCard(
                                property: property,
                                onOpen: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PropertyDetailsScreen(
                                        property: property,
                                      ),
                                    ),
                                  ).then((_) => _load());
                                },
                                onRemove: () => _remove(property.id),
                              );
                            },
                          ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlobalBottomNav(
              currentIndex: _selectedIndex,
              onTap: _onTabTapped,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptySavedState extends StatelessWidget {
  final String? subtitle;
  final VoidCallback onBrowse;

  const _EmptySavedState({this.subtitle, required this.onBrowse});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(size.width * 0.08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bookmark_border, size: 56, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              'No saved plans yet',
              style: AppFonts.heading2.copyWith(color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle ??
                  'Tap the bookmark icon on any plan to save it here for later.',
              style: AppFonts.secondaryText.copyWith(color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onBrowse,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.search),
              label: const Text('Browse plans'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SavedCard extends StatelessWidget {
  final PropertyModel property;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  const _SavedCard({
    required this.property,
    required this.onOpen,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      property.image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey[300],
                        child: Icon(Icons.image_not_supported, color: Colors.grey[600]),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(999),
                        child: IconButton(
                          onPressed: onRemove,
                          icon: const Icon(Icons.bookmark_remove),
                          tooltip: 'Remove',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      property.title,
                      style: AppFonts.heading2.copyWith(fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        property.excerpt,
                        style: AppFonts.secondaryText.copyWith(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

