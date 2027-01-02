import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/home_story_photo.dart';
import '../services/backend_service.dart';
import '../services/site_content_service.dart';
import '../theme/pact_brand.dart';
import 'site_image.dart';
import 'site_inline_editor.dart';

class HomeStoryCollage extends StatelessWidget {
  const HomeStoryCollage({super.key, required this.photos});

  final List<HomeStoryPhoto> photos;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (SiteContentService.editing.value && !SiteEditorReadOnly.of(context))
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => showDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => const _CollageEditor(),
            ),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Edit collage photos'),
          ),
        ),
      _CollageCanvas(
        photos: photos,
        photoBuilder: (photo) => SiteImage(
          contentKey: photo.contentKey,
          original: _originalImage(photo),
        ),
      ),
    ],
  );
}

Image _originalImage(HomeStoryPhoto photo) {
  if (photo.asset case final String asset) {
    return Image.asset(asset, fit: BoxFit.cover, excludeFromSemantics: true);
  }
  return Image.network(
    photo.upload!,
    fit: BoxFit.cover,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => const ColoredBox(color: PactBrand.blueWash),
  );
}

class _CollageCanvas extends StatelessWidget {
  const _CollageCanvas({
    required this.photos,
    required this.photoBuilder,
    this.selectedId,
    this.onSelect,
    this.onMove,
    this.minimumHeight = 0,
  });

  final List<HomeStoryPhoto> photos;
  final Widget Function(HomeStoryPhoto) photoBuilder;
  final String? selectedId;
  final ValueChanged<String>? onSelect;
  final void Function(String, Offset)? onMove;
  final double minimumHeight;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final width = bounds.maxWidth;
      return SizedBox(
        height:
            width * math.max(minimumHeight, HomeStoryPhoto.heightOf(photos)),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final photo in photos)
              Positioned(
                key: ValueKey(photo.id),
                left: width * photo.rect.left,
                top: width * photo.rect.top,
                width: width * photo.rect.width,
                height: width * photo.rect.height,
                child: _tile(photo, width),
              ),
          ],
        ),
      );
    },
  );

  Widget _tile(HomeStoryPhoto photo, double width) {
    Widget image = ClipRRect(
      key: ValueKey('home-story-photo-${photo.id}'),
      borderRadius: BorderRadius.circular(5),
      child: photoBuilder(photo),
    );
    if (photo.id == selectedId) {
      image = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(color: PactBrand.blue, width: 3),
          borderRadius: BorderRadius.circular(5),
        ),
        child: image,
      );
    }
    final rotated = Transform.rotate(angle: photo.angle, child: image);
    if (onSelect == null) return rotated;
    return Semantics(
      button: true,
      selected: photo.id == selectedId,
      label: 'Collage photo ${photos.indexOf(photo) + 1}',
      child: MouseRegion(
        cursor: SystemMouseCursors.move,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onSelect!(photo.id),
          onPanStart: (_) => onSelect!(photo.id),
          onPanUpdate: (event) => onMove!(photo.id, event.delta / width),
          child: rotated,
        ),
      ),
    );
  }
}

class _CollageEditor extends StatefulWidget {
  const _CollageEditor();

  @override
  State<_CollageEditor> createState() => _CollageEditorState();
}

class _CollageEditorState extends State<_CollageEditor> {
  late final _expected = SiteContentService.published(homeStoryLayoutKey);
  late final String? _account;
  late final _photos = [...HomeStoryPhoto.fromPublished(_expected)];
  final _pending = <String, PlatformFile>{};
  final _uploaded = <String, String>{};
  String? _selectedId;
  String? _error;
  bool _busy = false;

  HomeStoryPhoto? get _selected =>
      _photos.where((photo) => photo.id == _selectedId).firstOrNull;

  bool get _canContinue =>
      mounted &&
      _account != null &&
      BackendService.user?.id == _account &&
      SiteContentService.editing.value;

  @override
  void initState() {
    super.initState();
    _selectedId = _photos.firstOrNull?.id;
    // Capture the account at opening time, before any asynchronous operation.
    _account = BackendService.user?.id;
  }

  void _change(String id, HomeStoryPhoto Function(HomeStoryPhoto) change) {
    final index = _photos.indexWhere((photo) => photo.id == id);
    if (index < 0 || _busy) return;
    setState(() => _photos[index] = change(_photos[index]));
  }

  Future<void> _add() async {
    setState(() => _busy = true);
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
        withData: true,
      );
      if (!_canContinue || result == null) return;
      final file = result.files.single;
      SiteContentService.validateImage(file.bytes, file.extension ?? '');
      final codec = await ui.instantiateImageCodec(
        file.bytes!,
        targetWidth: 320,
      );
      try {
        final frame = await codec.getNextFrame();
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
      if (!_canContinue) return;
      final id =
          'photo-${DateTime.now().microsecondsSinceEpoch}-${math.Random.secure().nextInt(1 << 30)}';
      setState(() {
        final top = HomeStoryPhoto.heightOf(_photos);
        _pending[id] = file;
        _photos.add(
          HomeStoryPhoto(id, Rect.fromLTWH(.10, top, .47, .34), -.045),
        );
        _selectedId = id;
        _error = null;
      });
    } catch (_) {
      if (mounted)
        setState(
          () =>
              _error = 'Choose a JPG, PNG or WebP picture smaller than 10 MB.',
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (!_canContinue || !await SiteContentService.canEdit()) {
        throw StateError('Sign in with an editor account.');
      }
      final published = <HomeStoryPhoto>[];
      for (final photo in _photos) {
        if (!_canContinue) return;
        final file = _pending[photo.id];
        if (file == null) {
          published.add(photo);
          continue;
        }
        final url = _uploaded[photo.id] ??=
            await SiteContentService.uploadImage(file.bytes!, file.extension!);
        published.add(photo.withUpload(url));
      }
      if (!_canContinue) return;
      await SiteContentService.saveExpected(
        homeStoryLayoutKey,
        HomeStoryPhoto.encode(published),
        expected: _expected,
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (SiteContentService.isConflict(error))
        await SiteContentService.initialize();
      if (mounted) setState(() => _error = SiteContentService.saveError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _previewPhoto(HomeStoryPhoto photo) {
    if (_pending[photo.id] case final PlatformFile file) {
      return Image.memory(file.bytes!, fit: BoxFit.cover);
    }
    if (SiteContentService.published(photo.contentKey) case final String url) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _originalImage(photo),
      );
    }
    return _originalImage(photo);
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: SiteContentService.editing,
    builder: (context, editing, _) {
      final active =
          editing && _account != null && _account == BackendService.user?.id;
      final selected = _selected;
      return PopScope(
        canPop: !_busy,
        child: AlertDialog(
          title: const Text('Edit collage photos'),
          content: SizedBox(
            width: 515,
            child: active
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Drag a photo to move it. Select a photo to resize or remove it.',
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: _busy ? null : _add,
                            icon: const Icon(Icons.upload),
                            label: const Text('Upload photo'),
                          ),
                          TextButton(
                            onPressed: _busy || selected == null
                                ? null
                                : () => setState(() {
                                    _photos.remove(selected);
                                    _selectedId = _photos.firstOrNull?.id;
                                  }),
                            child: const Text('Remove selected photo'),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Text('Photo size'),
                          Expanded(
                            child: Slider(
                              label: selected == null
                                  ? null
                                  : '${(selected.rect.width * 100).round()}%',
                              value:
                                  selected?.rect.width.clamp(.12, .96) ?? .12,
                              min: .12,
                              max: .96,
                              onChanged: _busy || selected == null
                                  ? null
                                  : (width) => _change(
                                      selected.id,
                                      (photo) => photo.resize(width),
                                    ),
                            ),
                          ),
                        ],
                      ),
                      if (_error case final String error)
                        Text(
                          error,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      const SizedBox(height: 12),
                      Flexible(
                        child: SingleChildScrollView(
                          child: _CollageCanvas(
                            photos: _photos,
                            photoBuilder: _previewPhoto,
                            minimumHeight: 1.29,
                            selectedId: _selectedId,
                            onSelect: (id) {
                              if (!_busy) setState(() => _selectedId = id);
                            },
                            onMove: (id, delta) =>
                                _change(id, (photo) => photo.move(delta)),
                          ),
                        ),
                      ),
                    ],
                  )
                : const Text(
                    'Sign in with an editor account to edit the collage.',
                  ),
          ),
          actions: [
            TextButton(
              onPressed: _busy ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: _busy || !active ? null : _save,
              child: Text(_busy ? 'Working…' : 'Save collage'),
            ),
          ],
        ),
      );
    },
  );
}
