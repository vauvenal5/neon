import 'package:files_app/files_lib.dart';
import 'package:flutter/material.dart';
import 'package:neon_framework/models.dart';

/// Shows the Files browser with the Photos app's gallery-only filter.
class FavoritesFilesPage extends StatelessWidget {
  const FavoritesFilesPage({required ValueKey<String> key}) : super(key: key);

  @override
  Widget build(BuildContext context) => FilesMainPage(
        mimeFilter: const MimeFilter.gallery(favoritesOnly: true),
        scrollKeyPrefix: (super.key! as ValueKey<String>).value,
      );
}
