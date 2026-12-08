import 'package:flutter/material.dart';
import 'package:neon_framework/utils.dart';
import 'package:neon_framework/widgets.dart';
import 'package:photos_app/src/pages/category.dart';
import 'package:photos_app/src/pages/favorites.dart';
import 'package:photos_app/src/pages/files.dart';
import 'package:photos_app/src/widgets/photos_navigation_bar.dart';

class PhotosMainPage extends StatefulWidget {
  const PhotosMainPage({
    super.key,
  });

  @override
  State<PhotosMainPage> createState() => _PhotosMainPageState();
}

class _PhotosMainPageState extends State<PhotosMainPage> {
  // Keep the navigation choice across the account-keyed home page being recreated.
  static var _selectedView = PhotosSelectedView.category;

  // Keep reset versions separate so reselecting one tab preserves the other tabs' scroll positions.
  final Map<PhotosSelectedView, int> _tabResetVersions = {
    PhotosSelectedView.category: 0,
    PhotosSelectedView.browse: 0,
    PhotosSelectedView.favorites: 0,
  };

  @override
  Widget build(BuildContext context) {
    final tabKey = '${_selectedView.name}-${_tabResetVersions[_selectedView]}';

    return Scaffold(
      // Keep the selected tab and displayed Photos view in sync.
      bottomNavigationBar: PhotosNavigationBar(
        selectedApp: _selectedView,
        onSelected: (view) {
          // Clear the shared app-bar selection before disposing the page that owns it.
          NeonProvider.of<NeonAppBarController>(context).selection?.clear();
          setState(() {
            if (view == _selectedView) {
              _tabResetVersions[view] = _tabResetVersions[view]! + 1;
            }
            _PhotosMainPageState._selectedView = view;
          });
        },
      ),
      body: switch (_selectedView) {
        PhotosSelectedView.category => PhotosCategoryPage(key: ValueKey(tabKey)),
        PhotosSelectedView.browse => PhotosFilesPage(key: ValueKey(tabKey)),
        PhotosSelectedView.favorites => FavoritesFilesPage(key: ValueKey(tabKey)),
      },
    );
  }
}
