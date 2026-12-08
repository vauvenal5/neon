import 'package:files_app/files_lib.dart';
import 'package:flutter/material.dart';
import 'package:neon_framework/models.dart';

/// Shows the Files browser with the Photos app's gallery-only filter.
class FavoritesFilesPage extends StatelessWidget {
  const FavoritesFilesPage({super.key});

  @override
  Widget build(BuildContext context) => const FilesMainPage(mimeFilter: MimeFilter.gallery(favoritesOnly: true));
}
