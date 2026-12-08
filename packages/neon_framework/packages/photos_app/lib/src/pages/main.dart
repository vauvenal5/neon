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
  // Change this token to recreate the selected page when its tab is tapped again.
  var _tabResetVersion = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keep the selected tab and displayed Photos view in sync.
      bottomNavigationBar: PhotosNavigationBar(
        selectedApp: _selectedView,
        onSelected: (view) {
          // Clear the shared app-bar selection before disposing the page that owns it.
          NeonProvider.of<NeonAppBarController>(context).selection?.clear();
          setState(() {
            if (view == _selectedView) {
              _tabResetVersion++;
            }
            _PhotosMainPageState._selectedView = view;
          });
        },
      ),
      body: switch (_selectedView) {
        PhotosSelectedView.category => PhotosCategoryPage(
            key: ValueKey('${PhotosSelectedView.category.name}-$_tabResetVersion'),
          ),
        PhotosSelectedView.browse => PhotosFilesPage(
            key: ValueKey('${PhotosSelectedView.browse.name}-$_tabResetVersion'),
          ),
        PhotosSelectedView.favorites => FavoritesFilesPage(
            key: ValueKey('${PhotosSelectedView.favorites.name}-$_tabResetVersion'),
          ),
      },
    );
  }
}
