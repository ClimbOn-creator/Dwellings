import 'package:flutter/material.dart';

import '../theme/pact_brand.dart';
import 'profile_photo.dart';

const pactWorkspaceSurface = Color(0xFFF5F7F6);

/// The cover fades into the identity and workspace instead of ending in a card.
class PactWorkspaceProfileHeader extends StatelessWidget {
  const PactWorkspaceProfileHeader({
    super.key,
    required this.name,
    required this.photoUrl,
    required this.coverUrl,
    required this.headline,
    required this.verified,
    required this.actions,
    this.onAvatar,
    this.onCover,
  });

  final String name, photoUrl, coverUrl, headline;
  final bool verified;
  final List<Widget> actions;
  final VoidCallback? onAvatar, onCover;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final wide = bounds.maxWidth >= 850;
      final inset = wide ? 36.0 : 20.0;
      final coverHeight = wide ? 390.0 : 304.0;
      final avatarSize = wide ? 104.0 : 78.0;
      final fallback = Image.asset(
        'assets/images/pact-river.jpg',
        fit: BoxFit.cover,
      );
      return Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SizedBox(
              key: const Key('pactus-profile-cover'),
              height: coverHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  coverUrl.isEmpty
                      ? fallback
                      : Image.network(
                          coverUrl,
                          alignment: Alignment.center,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => fallback,
                        ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Color(0x48F5F7F6),
                          pactWorkspaceSurface,
                        ],
                        stops: [.38, .73, 1],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (onCover != null)
            Positioned(
              top: 16,
              right: inset,
              child: FilledButton.tonalIcon(
                onPressed: onCover,
                icon: const Icon(Icons.photo_camera_outlined, size: 18),
                label: const Text('Change cover photo'),
              ),
            ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  inset,
                  coverHeight - 96,
                  inset,
                  20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Stack(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: pactWorkspaceSurface,
                                shape: BoxShape.circle,
                              ),
                              child: ProfilePhoto(
                                size: avatarSize,
                                photoUrl: photoUrl,
                              ),
                            ),
                            if (onAvatar != null)
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: IconButton.filled(
                                  tooltip: 'Change profile photo',
                                  onPressed: onAvatar,
                                  icon: const Icon(
                                    Icons.camera_alt_outlined,
                                    size: 17,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      name,
                                      style: TextStyle(
                                        fontSize: wide ? 36 : 24,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -.65,
                                        color: PactBrand.navy,
                                      ),
                                    ),
                                  ),
                                  if (verified)
                                    const Padding(
                                      padding: EdgeInsets.only(left: 6),
                                      child: Icon(
                                        Icons.verified_outlined,
                                        size: 19,
                                        color: PactBrand.blue,
                                      ),
                                    ),
                                ],
                              ),
                              if (headline.isNotEmpty)
                                Text(
                                  headline,
                                  style: const TextStyle(
                                    color: PactBrand.slate,
                                    height: 1.45,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (actions.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        alignment: wide
                            ? WrapAlignment.end
                            : WrapAlignment.start,
                        spacing: 8,
                        runSpacing: 8,
                        children: actions,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
