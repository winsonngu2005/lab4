import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'camera_screen.dart';
import 'database.dart';
import 'models.dart';
import 'theme.dart';

class AddOutfitSheet extends StatefulWidget {
  const AddOutfitSheet({super.key, required this.user, required this.category});

  final User user;
  final String category;

  @override
  State<AddOutfitSheet> createState() => _AddOutfitSheetState();
}

class _AddOutfitSheetState extends State<AddOutfitSheet> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  Uint8List? _image;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    final bytes = await CameraScreen.takePhoto(context);
    if (!mounted || bytes == null) return;

    setState(() {
      _image = bytes;
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;

    final image = _image;
    if (image == null) {
      setState(() => _error = 'Take a photo of your outfit first.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await db.addOutfit(
        userId: widget.user.id,
        category: widget.category,
        title: _title.text,
        notes: _notes.text,
        image: image,
      );

      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save the outfit. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final aesthetic = aestheticById(widget.category)!;
    final image = _image;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Eyebrow('Add to wardrobe'),
          const SizedBox(height: 4),
          Text('New fit', style: serif(30)),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: StylePill(aesthetic: aesthetic),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 230,
            child: Material(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _saving ? null : _takePhoto,
                child: image == null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              size: 32,
                              color:
                                  Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? readable(Color(aesthetic.color))
                                  : Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(height: 12),
                            const Text('Tap to take a photo'),
                          ],
                        ),
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.memory(image, fit: BoxFit.cover),
                          const Positioned(
                            right: 12,
                            bottom: 12,
                            child: Chip(label: Text('Retake')),
                          ),
                        ],
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notes,
            textCapitalization: TextCapitalization.sentences,
            minLines: 1,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            ErrorBanner(_error!),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(_saving ? 'Saving…' : 'Save outfit'),
          ),
        ],
      ),
    );
  }
}
