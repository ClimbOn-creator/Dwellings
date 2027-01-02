import '../services/requested_pactus_logo_update.dart';
import 'dart:ui' as ui;
import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../services/backend_service.dart';
import '../services/site_content_service.dart';

final siteEditorRouteObserver = RouteObserver<PageRoute<dynamic>>();

/// Leaves saved public content visible while excluding a workspace from editing.
class SiteEditorReadOnly extends StatefulWidget {
  const SiteEditorReadOnly({super.key, required this.child});
  final Widget child;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ReadOnlyContent>() != null;

  @override
  State<SiteEditorReadOnly> createState() => _SiteEditorReadOnlyState();
}

class _SiteEditorReadOnlyState extends State<SiteEditorReadOnly>
    with RouteAware {
  PageRoute<dynamic>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute && route != _route) {
      siteEditorRouteObserver.unsubscribe(this);
      _route = route;
      siteEditorRouteObserver.subscribe(this, route);
    }
  }

  void _visibility() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && (_route?.isCurrent ?? false)) {
      SiteEditorOverlayGate.hide(this);
    } else {
      SiteEditorOverlayGate.restore(this);
    }
  });

  @override
  void didPush() => _visibility();
  @override
  void didPopNext() => _visibility();
  @override
  void didPushNext() => _visibility();
  @override
  void didPop() => _visibility();

  @override
  void dispose() {
    siteEditorRouteObserver.unsubscribe(this);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => SiteEditorOverlayGate.restore(this),
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ReadOnlyContent(child: widget.child);
}

class _ReadOnlyContent extends InheritedWidget {
  const _ReadOnlyContent({required super.child});
  @override
  bool updateShouldNotify(_ReadOnlyContent oldWidget) => false;
}

/// Private workspaces can hide the public-copy editor without changing saved
/// copy, editing preferences or authorization. Tokens support overlapping routes.
class SiteEditorOverlayGate {
  static final _owners = <Object>{};
  static final hidden = ValueNotifier<bool>(false);
  static void hide(Object owner) {
    _owners.add(owner);
    hidden.value = _owners.isNotEmpty;
  }

  static void restore(Object owner) {
    _owners.remove(owner);
    hidden.value = _owners.isNotEmpty;
  }
}

/// Kept outside routes so editor mode follows every page and modal.
class SiteEditorShell extends StatefulWidget {
  const SiteEditorShell({super.key, required this.child});
  final Widget child;
  @override
  State<SiteEditorShell> createState() => _SiteEditorShellState();
}

class _SiteEditorShellState extends State<SiteEditorShell> {
  StreamSubscription<dynamic>? _auth;
  Timer? _refresh;
  int _request = 0;
  bool _allowed = false;
  @override
  void initState() {
    super.initState();
    _check();
    _auth = BackendService.authChanges?.listen((_) {
      // Revoke immediately, including direct switches between signed-in users.
      SiteContentService.editing.value = false;
      if (mounted) setState(() => _allowed = false);
      _check();
    });
    _refresh = Timer.periodic(const Duration(seconds: 30), (_) async {
      await SiteContentService.initialize();
      await _check();
    });
  }

  Future<void> _check() async {
    final request = ++_request;
    final allowed = await SiteContentService.canEdit();
    if (!mounted || request != _request) return;
    if (!allowed) SiteContentService.editing.value = false;
    setState(() => _allowed = allowed);
    if (allowed) await RequestedPactusLogoUpdate.publishIfNeeded();
  }

  @override
  void dispose() {
    _request++;
    _auth?.cancel();
    _refresh?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: SiteEditorOverlayGate.hidden,
    builder: (context, hidden, _) => Stack(
      children: [
        Positioned.fill(child: widget.child),
        if (_allowed && !hidden)
          Positioned(
            bottom: MediaQuery.viewPaddingOf(context).bottom + 12,
            right: 12,
            child: Material(
              elevation: 8,
              borderRadius: BorderRadius.circular(24),
              child: ValueListenableBuilder<bool>(
                valueListenable: SiteContentService.editing,
                builder: (context, editing, _) => Padding(
                  padding: const EdgeInsets.all(6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FilledButton.icon(
                        onPressed: () =>
                            SiteContentService.editing.value = !editing,
                        icon: Icon(editing ? Icons.check : Icons.edit_outlined),
                        label: Text(
                          editing ? 'Done editing' : 'Edit this page',
                        ),
                      ),
                      if (editing)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.touch_app_outlined,
                            semanticLabel: 'Click text or a picture, then Edit',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class SiteEditTarget extends StatelessWidget {
  const SiteEditTarget({
    super.key,
    required this.contentKey,
    required this.fallback,
    required this.child,
    this.image = false,
  });
  final String contentKey;
  final String fallback;
  final Widget child;
  final bool image;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: SiteContentService.editing,
    builder: (context, editing, _) {
      if (!editing || SiteEditorReadOnly.of(context)) return child;
      final target =
          !image && SiteContentService.text(contentKey, fallback).isEmpty
          ? const Text('Empty text · click to edit')
          : child;
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () =>
              selectSiteContent(context, contentKey, fallback, image: image),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFF3578DD)),
            ),
            child: target,
          ),
        ),
      );
    },
  );
}

Future<void> selectSiteContent(
  BuildContext context,
  String key,
  String fallback, {
  bool image = false,
}) async {
  final edit = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(image ? 'Selected picture' : 'Selected text'),
      content: image
          ? const Text('Replace this picture with an image from your device.')
          : Text(
              SiteContentService.text(key, fallback),
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
            ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, true),
          icon: const Icon(Icons.edit),
          label: const Text('Edit'),
        ),
      ],
    ),
  );
  if (edit != true || !context.mounted || !SiteContentService.editing.value)
    return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        _ContentDialog(contentKey: key, fallback: fallback, image: image),
  );
}

Future<void> editSiteText(
  BuildContext context,
  String key, {
  required String title,
  required String instructions,
  required String? Function(String) validate,
}) async {
  if (!SiteContentService.editing.value || SiteEditorReadOnly.of(context)) {
    return;
  }
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ContentDialog(
      contentKey: key,
      fallback: '',
      image: false,
      title: title,
      instructions: instructions,
      validate: validate,
    ),
  );
}

class _ContentDialog extends StatefulWidget {
  const _ContentDialog({
    required this.contentKey,
    required this.fallback,
    required this.image,
    this.title,
    this.instructions,
    this.validate,
  });
  final String contentKey;
  final String fallback;
  final bool image;
  final String? title, instructions;
  final String? Function(String)? validate;
  @override
  State<_ContentDialog> createState() => _ContentDialogState();
}

class _ContentDialogState extends State<_ContentDialog> {
  late final TextEditingController _text;
  late final String? _expected;
  PlatformFile? _file;
  bool _busy = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    _expected = SiteContentService.published(widget.contentKey);
    _text = TextEditingController(
      text: SiteContentService.text(widget.contentKey, widget.fallback),
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
        withData: true,
      );
      if (!mounted || result == null) return;
      final file = result.files.single;
      SiteContentService.validateImage(file.bytes, file.extension ?? '');
      final codec = await ui.instantiateImageCodec(
        file.bytes!,
        targetWidth: 512,
      );
      try {
        final frame = await codec.getNextFrame();
        frame.image.dispose();
      } finally {
        codec.dispose();
      }
      if (!mounted) return;
      setState(() {
        _file = file;
        _error = null;
      });
    } catch (_) {
      if (mounted)
        setState(
          () =>
              _error = 'Choose a JPG, PNG or WebP picture smaller than 10 MB.',
        );
    }
  }

  Future<void> _save({bool reset = false}) async {
    final validationError = reset ? null : widget.validate?.call(_text.text);
    if (validationError != null) {
      setState(() => _error = validationError);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    String? uploaded;
    try {
      if (!await SiteContentService.canEdit())
        throw StateError('Sign in again with an editor account.');
      if (reset) {
        await SiteContentService.reset(widget.contentKey, expected: _expected);
      } else {
        var value = _text.text;
        if (widget.image) {
          if (_file == null)
            throw StateError('Choose a replacement picture first.');
          uploaded = await SiteContentService.uploadImage(
            _file!.bytes!,
            _file!.extension!,
          );
          value = uploaded;
        }
        await SiteContentService.saveExpected(
          widget.contentKey,
          value,
          expected: _expected,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (uploaded != null) await SiteContentService.discardUpload(uploaded);
      if (SiteContentService.isConflict(error))
        await SiteContentService.initialize();
      if (mounted)
        setState(
          () => _error =
              'Could not save. Your changes are still here. ${SiteContentService.saveError(error)}',
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AlertDialog(
      title: Text(
        widget.title ?? (widget.image ? 'Replace picture' : 'Edit text'),
      ),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Saving publishes this change for everyone.'),
              if (widget.instructions case final String instructions) ...[
                const SizedBox(height: 8),
                Text(instructions),
              ],
              if (widget.fallback.contains('{{value'))
                const Text(
                  'Keep {{value1}}, {{value2}}, and other placeholders where the app should insert live values.',
                ),
              const SizedBox(height: 16),
              if (widget.image) ...[
                if (_file?.bytes != null)
                  Image.memory(
                    _file!.bytes!,
                    height: 200,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const Text(
                      'This image could not be previewed. Choose another file.',
                    ),
                  ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : _pick,
                  icon: const Icon(Icons.upload),
                  label: Text(_file?.name ?? 'Upload a picture'),
                ),
                const Text('JPG, PNG or WebP · up to 10 MB'),
              ] else
                TextField(
                  controller: _text,
                  enabled: !_busy,
                  autofocus: true,
                  minLines: 3,
                  maxLines: 12,
                  maxLength: 12000,
                  decoration: const InputDecoration(
                    labelText: 'Text',
                    alignLabelWithHint: true,
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        if (_expected != null)
          TextButton(
            onPressed: _busy ? null : () => _save(reset: true),
            child: const Text('Restore original'),
          ),
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _busy || (widget.image && _file == null) ? null : _save,
          child: Text(_busy ? 'Saving…' : 'Save'),
        ),
      ],
    ),
  );
}

/// Existing records keep their own access checks and persistence paths.
class SiteRecordEditTarget extends StatelessWidget {
  const SiteRecordEditTarget({
    super.key,
    required this.child,
    required this.onEdit,
    this.label = 'listing',
  });
  final Widget child;
  final Future<void> Function() onEdit;
  final String label;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: SiteContentService.editing,
    builder: (context, editing, _) => !editing || SiteEditorReadOnly.of(context)
        ? child
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              final edit = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Selected $label'),
                  content: Text('Edit this $label using its own editor.'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Edit'),
                    ),
                  ],
                ),
              );
              if (edit == true &&
                  context.mounted &&
                  SiteContentService.editing.value)
                await onEdit();
            },
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFF3578DD)),
              ),
              child: child,
            ),
          ),
  );
}
