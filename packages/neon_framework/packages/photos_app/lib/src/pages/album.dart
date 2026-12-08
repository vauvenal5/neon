import 'package:flutter/material.dart';
import 'package:neon_framework/models.dart';
import 'package:neon_framework/widgets.dart';
import 'package:nextcloud/webdav.dart' as webdav;
import 'package:photos_app/src/widgets/category.dart';

class AlbumPage extends StatelessWidget {
  const AlbumPage({
    required this.uri,
    required this.recursive,
    this.favoritesOnly = false,
    super.key,
  });

  final webdav.PathUri uri;
  final bool recursive;
  final bool favoritesOnly;

  @override
  Widget build(BuildContext context) {
    return NeonAppBarProvider(
      title: uri.name,
      builder: (context, appBar) => Scaffold(
        appBar: appBar,
        body: CategoryView(
          uri: uri,
          recursive: recursive,
          // The browser bloc applies this filter only when the Focus URI is the favorites root.
          mimeFilter: MimeFilter.images(favoritesOnly: favoritesOnly),
        ),
      ),
    );
  }
}
