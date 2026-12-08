import 'package:flutter/material.dart';

/// Filter for MIME types to be shown in different views.
@immutable
class MimeFilter {
  /// Creates a new [MimeFilter] with MIME, directory, and favorites filtering options.
  const MimeFilter({
    required this.activeMimeRegex,
    required this.showDirectories,
    this.favoritesOnly = false,
  });

  /// A [MimeFilter] which allows all MIME types and shows directories.
  const MimeFilter.files() : this(activeMimeRegex: '.*', showDirectories: true);

  /// A [MimeFilter] which allows only MIME types starting with "image/" and hides directories.
  const MimeFilter.images({bool favoritesOnly = false})
      : this(activeMimeRegex: 'image/.*', showDirectories: false, favoritesOnly: favoritesOnly);

  /// A [MimeFilter] which allows only MIME types starting with "image/" and directories.
  const MimeFilter.gallery({bool favoritesOnly = false})
      : this(activeMimeRegex: 'image/.*', showDirectories: true, favoritesOnly: favoritesOnly);

  /// Regex pattern defining the active MIME types.
  final String activeMimeRegex;

  /// Whether to show directories.
  final bool showDirectories;

  /// Whether to return only favorites from the server.
  final bool favoritesOnly;
}
