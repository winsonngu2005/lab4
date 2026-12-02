import 'package:flutter/material.dart';

import 'database.dart';
import 'models.dart';
import 'theme.dart';

class AestheticPickerScreen extends StatefulWidget {
  const AestheticPickerScreen({
    super.key,
    required this.user,
    required this.onSaved,
    required this.onLogout,
    this.onCancel,
  });

  final User user;
  final ValueChanged<String> onSaved;
  final VoidCallback onLogout;
  final VoidCallback? onCancel;

  @override
  State<AestheticPickerScreen> createState() => _AestheticPickerScreenState();
}

class _AestheticPickerScreenState extends State<AestheticPickerScreen> {
  late String? _selected = widget.user.aesthetic;
  bool _saving = false;

  Future<void> _save() async {
    final selected = _selected;
    if (selected == null || _saving) return;

    setState(() => _saving = true);
    try {
      await db.setAesthetic(widget.user.id, selected);
      if (mounted) widget.onSaved(selected);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final picked = aestheticById(_selected);
    final accent = picked == null ? AppColors.brand : Color(picked.color);

    return AnimatedTheme(
      data: appTheme(accent),
      child: Scaffold(
        body: GlowBackground(
          color: accent,
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 4, 12, 0),
                        child: Row(
                          children: [
                            if (widget.onCancel != null)
                              IconButton(
                                tooltip: 'Back to my wardrobe',
                                onPressed: widget.onCancel,
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: _saving ? null : widget.onLogout,
                              icon: const Icon(Icons.logout_rounded, size: 18),
                              label: const Text('Log out'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Eyebrow('Hey ${displayName(widget.user.email)}'),
                            const SizedBox(height: 10),
                            Text.rich(
                              TextSpan(
                                children: [
                                  const TextSpan(text: "What's your "),
                                  TextSpan(
                                    text: 'vibe?',
                                    style: TextStyle(
                                      color:
                                          Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? readable(accent)
                                          : ColorScheme.fromSeed(
                                              seedColor: accent,
                                            ).primary,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ),
                              style: serif(44),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Pick the aesthetic that feels most like you. '
                              'You can change it any time.',
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.45,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 240,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              mainAxisExtent: 210,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final aesthetic = aesthetics[index];
                          return _AestheticCard(
                            aesthetic: aesthetic,
                            selected: aesthetic.id == _selected,
                            onTap: _saving
                                ? null
                                : () =>
                                      setState(() => _selected = aesthetic.id),
                          );
                        }, childCount: aesthetics.length),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: picked == null || _saving ? null : _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(
                      picked == null
                          ? 'Pick an aesthetic'
                          : 'Save my aesthetic',
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AestheticCard extends StatelessWidget {
  const _AestheticCard({
    required this.aesthetic,
    required this.selected,
    required this.onTap,
  });

  final Aesthetic aesthetic;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(aesthetic.color);
    final radius = BorderRadius.circular(24);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            color.withValues(alpha: selected ? 0.85 : 0.5),
            const Color(0xFF16161B),
          ],
        ),
        border: Border.all(
          color: selected ? color : AppColors.line,
          width: selected ? 2 : 1,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(aestheticIcon(aesthetic.id), color: Colors.white),
                    if (selected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Colors.white,
                      ),
                  ],
                ),
                const Spacer(),
                Text(aesthetic.name, style: serif(22, color: Colors.white)),
                const SizedBox(height: 6),
                Text(
                  aesthetic.vibe,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12.5, color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
