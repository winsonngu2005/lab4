import 'package:flutter/material.dart';

import 'add_outfit_sheet.dart';
import 'database.dart';
import 'models.dart';
import 'outfit_view_page.dart';
import 'theme.dart';

class WardrobeScreen extends StatefulWidget {
  const WardrobeScreen({
    super.key,
    required this.user,
    required this.onChangeStyle,
    required this.onLogout,
    this.onToggleTheme,
  });

  final User user;
  final VoidCallback onChangeStyle;
  final VoidCallback onLogout;
  final Future<void> Function()? onToggleTheme;

  @override
  State<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends State<WardrobeScreen> {
  List<Outfit> _outfits = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadOutfits();
  }

  Future<void> _loadOutfits() async {
    final outfits = await db.outfits(
      widget.user.id,
      category: widget.user.aesthetic,
    );

    if (!mounted) return;
    setState(() {
      _outfits = outfits;
      _loaded = true;
    });
  }

  Future<void> _addOutfit() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) =>
          AddOutfitSheet(user: widget.user, category: widget.user.aesthetic!),
    );

    if (saved == true && mounted) await _loadOutfits();
  }

  Future<void> _viewOutfit(Outfit outfit) async {
    final confirmed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (context) => OutfitViewPage(outfit: outfit)),
    );

    if (confirmed != true || !mounted) return;
    await db.deleteOutfit(widget.user.id, outfit.id);
    if (mounted) await _loadOutfits();
  }

  @override
  Widget build(BuildContext context) {
    final aesthetic = aestheticById(widget.user.aesthetic)!;
    final count = _outfits.length;
    final onToggleTheme = widget.onToggleTheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) widget.onChangeStyle();
      },
      child: Scaffold(
        floatingActionButton: count == 0
            ? null
            : FloatingActionButton.extended(
                onPressed: _addOutfit,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text('Add outfit'),
              ),
        body: GlowBackground(
          color: Color(aesthetic.color),
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StylePill(
                                  aesthetic: aesthetic,
                                  onTap: widget.onChangeStyle,
                                  trailing: Icons.expand_more,
                                ),
                                const Spacer(),
                                if (onToggleTheme != null)
                                  ThemeToggleButton(onToggle: onToggleTheme),
                                IconButton(
                                  tooltip: 'Log out',
                                  onPressed: widget.onLogout,
                                  icon: const Icon(Icons.logout_rounded),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Eyebrow(
                              count == 1 ? '1 fit saved' : '$count fits saved',
                            ),
                            const SizedBox(height: 8),
                            Text('My Wardrobe', style: serif(42)),
                            const SizedBox(height: 8),
                            Text(aesthetic.vibe),
                          ],
                        ),
                      ),
                    ),
                    if (!_loaded)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_outfits.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(aestheticIcon(aesthetic.id), size: 46),
                                const SizedBox(height: 16),
                                Text(
                                  'Your ${aesthetic.name} closet is empty',
                                  textAlign: TextAlign.center,
                                  style: serif(28),
                                ),
                                const SizedBox(height: 20),
                                FilledButton.icon(
                                  onPressed: _addOutfit,
                                  icon: const Icon(Icons.add_a_photo_outlined),
                                  label: const Text('Add your first fit'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 240,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                childAspectRatio: 0.8,
                              ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _OutfitTile(
                              outfit: _outfits[index],
                              onTap: () => _viewOutfit(_outfits[index]),
                            ),
                            childCount: count,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutfitTile extends StatelessWidget {
  const _OutfitTile({required this.outfit, required this.onTap});

  final Outfit outfit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: 'outfit-${outfit.id}',
            child: Image.memory(outfit.image, fit: BoxFit.cover),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black87],
              ),
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  outfit.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  formatDate(outfit.createdAt),
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(onTap: onTap),
          ),
        ],
      ),
    );
  }
}
