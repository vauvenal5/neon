import 'package:nextcloud/webdav.dart' as webdav;

/// Whether favorites-only filtering should be applied at the given directory.
bool isFavoritesOnlyAtRoot({required bool favoritesOnly, required webdav.PathUri uri}) =>
    favoritesOnly && uri == webdav.PathUri.cwd();
