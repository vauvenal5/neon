import 'package:flutter/material.dart';
import 'package:neon_framework/utils.dart';
import 'package:photos_app/src/blocs/bloc.dart';
import 'package:photos_app/src/widgets/category.dart';

/// Shows the Photos app's category timeline for the configured Photos home path.
class PhotosCategoryPage extends StatelessWidget {
  const PhotosCategoryPage({required ValueKey<String> key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final accountOptions = NeonProvider.of<PhotosBloc>(context, listen: true).accountOptions;

    return ValueListenableBuilder(
      valueListenable: accountOptions.mainRecursionModeOption,
      builder: (context, mode, child) => ValueListenableBuilder(
        valueListenable: accountOptions.photosHomePathOption,
        builder: (context, value, child) {
          // Missing Ask state falls back to non-recursive discovery without affecting the main view.
          final recursive = mode.resolve(askAction: () => accountOptions.recursion ?? false);

          return CategoryView(
            uri: value,
            recursive: recursive,
            scrollKeyPrefix: (super.key! as ValueKey<String>).value,
          );
        },
      ),
    );
  }
}
