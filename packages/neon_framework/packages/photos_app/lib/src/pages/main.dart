import 'package:flutter/material.dart';
import 'package:neon_framework/utils.dart';
import 'package:photos_app/src/blocs/bloc.dart';
import 'package:photos_app/src/options.dart';
import 'package:photos_app/src/pages/favorites.dart';
import 'package:photos_app/src/pages/files.dart';
import 'package:photos_app/src/widgets/category.dart';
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

  late PhotosAccountOptions accountOptions;

  @override
  void didChangeDependencies() {
    // Refresh the account-scoped option when the active account provider changes.
    final bloc = NeonProvider.of<PhotosBloc>(context, listen: true);
    accountOptions = bloc.accountOptions;
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keep the selected tab and displayed Photos view in sync.
      bottomNavigationBar: PhotosNavigationBar(
        selectedApp: _selectedView,
        onSelected: (view) => setState(() => _PhotosMainPageState._selectedView = view),
      ),
      body: switch (_selectedView) {
        PhotosSelectedView.category => _buildCategoryView(),
        PhotosSelectedView.browse => const PhotosFilesPage(key: ValueKey(PhotosSelectedView.browse)),
        PhotosSelectedView.favorites => const FavoritesFilesPage(key: ValueKey(PhotosSelectedView.favorites)),
      },
    );
  }

  Widget _buildCategoryView() {
    return ValueListenableBuilder(
      valueListenable: accountOptions.mainRecursionModeOption,
      builder: (context, mode, child) => ValueListenableBuilder(
        valueListenable: accountOptions.photosHomePathOption,
        builder: (context, value, child) {
          // Missing Ask state falls back to non-recursive discovery without affecting the main view.
          final recursive = mode.resolve(askAction: () => accountOptions.recursion ?? false);

          return CategoryView(uri: value, recursive: recursive);
        },
      ),
    );
  }
}
