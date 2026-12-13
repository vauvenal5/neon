import 'dart:async';

import 'package:built_collection/built_collection.dart';
import 'package:files_app/l10n/localizations.dart';
import 'package:files_app/src/blocs/browser.dart';
import 'package:files_app/src/blocs/files.dart';
import 'package:files_app/src/models/file_details.dart';
import 'package:files_app/src/options.dart';
import 'package:files_app/src/sort/files.dart';
import 'package:files_app/src/utils/task.dart';
import 'package:files_app/src/widgets/actions.dart';
import 'package:files_app/src/widgets/file_list_tile.dart';
import 'package:files_app/src/widgets/navigator.dart';
import 'package:flutter/material.dart';
import 'package:neon_framework/blocs.dart';
import 'package:neon_framework/models.dart';
import 'package:neon_framework/sort_box.dart';
import 'package:neon_framework/utils.dart';
import 'package:neon_framework/widgets.dart';
import 'package:nextcloud/webdav.dart' as webdav;

class FilesBrowserView extends StatefulWidget {
  FilesBrowserView({
    required this.filesBloc,
    required this.uri,
    required this.mode,
    required this.setPath,
    required this.scrollKeyPrefix,
    this.hideUris = const {},
    this.mimeFilter = const MimeFilter.files(),
  }) : super(key: Key(uri.toString()));

  final FilesBloc filesBloc;
  final webdav.PathUri uri;
  final FilesBrowserMode mode;
  final void Function(webdav.PathUri uri) setPath;
  final Set<webdav.PathUri> hideUris;
  final MimeFilter mimeFilter;
  final String scrollKeyPrefix;

  @override
  State<FilesBrowserView> createState() => _FilesBrowserViewState();
}

class _FilesBrowserViewState extends State<FilesBrowserView> {
  late final FilesOptions options;
  late final FilesBrowserBloc bloc;
  late final StreamSubscription<Object> errorsSubscription;
  late final NeonAppBarController? appBarController;
  late final NeonMultiSelectController<FileDetails>? selection;

  @override
  void initState() {
    options = NeonProvider.of<FilesOptions>(context);
    if (widget.mode == FilesBrowserMode.browser) {
      appBarController = NeonProvider.of<NeonAppBarController>(context);
      selection = NeonMultiSelectController<FileDetails>(
        keyOf: (details) => details.uri,
        actionsBuilder: (selectedItems) => buildFilesActions(
          selectedItems: selectedItems,
          filesBloc: widget.filesBloc,
          parentUri: widget.uri,
        ),
      )..addListener(_onSelectionChanged);
      appBarController?.registerSelectionSession(ObjectKey(this), selection!);
    } else {
      appBarController = null;
      selection = null;
    }

    bloc = FilesBrowserBloc(
      filesBloc: widget.filesBloc,
      options: options,
      account: NeonProvider.of<Account>(context),
      uri: widget.uri,
      mode: widget.mode,
      hideUris: widget.hideUris,
      mimeFilter: widget.mimeFilter,
    );

    errorsSubscription = bloc.errors.listen((error) {
      if (mounted) {
        NeonError.showSnackbar(context, error);
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    appBarController?.clearSelectionSession(ObjectKey(this));
    selection
      ?..removeListener(_onSelectionChanged)
      ..dispose();
    unawaited(errorsSubscription.cancel());
    bloc.dispose();

    super.dispose();
  }

  bool get _isSelectionMode => widget.mode == FilesBrowserMode.browser && selection!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return ResultBuilder.behaviorSubject(
      subject: bloc.files,
      builder: (context, filesSnapshot) => StreamBuilder(
        stream: widget.filesBloc.uploadTasks,
        builder: (context, tasksSnapshot) => SortBoxBuilder(
          sortBox: filesSortBox,
          sortProperty: options.filesSortPropertyOption,
          sortBoxOrder: options.filesSortBoxOrderOption,
          presort: const {
            (property: FilesSortProperty.isFolder, order: SortBoxOrder.ascending),
          },
          input: filesSnapshot.data?.toList(),
          builder: (context, sorted) {
            final uploadingTaskTiles =
                tasksSnapshot.hasData ? buildUploadTasks(tasksSnapshot.requireData, sorted) : null;

            return NeonListView(
              scrollKey: '${widget.scrollKeyPrefix}-${widget.uri.path}',
              itemCount: sorted.length,
              itemBuilder: (context, index) {
                final file = sorted[index];

                final details = FileDetails.fromWebDav(file: file);
                return FileListTile(
                  key: ValueKey(file.etag!),
                  bloc: widget.filesBloc,
                  browserBloc: bloc,
                  details: details,
                  setPath: widget.setPath,
                  checkOpenInNeon: () => handleFileInNeon(sorted, file),
                  selectionMode: _isSelectionMode,
                  isSelected: selection?.isSelected(details) ?? false,
                  onSelect: widget.mode == FilesBrowserMode.browser ? () => selection!.toggle(details) : null,
                );
              },
              isLoading: filesSnapshot.isLoading,
              error: filesSnapshot.error,
              onRefresh: bloc.refresh,
              topFixedChildren: [
                if (widget.mode != FilesBrowserMode.browser || selection!.isEmpty)
                  Row(
                    children: [
                      Expanded(
                        child: FilesBrowserNavigator(
                          uri: widget.uri,
                          bloc: widget.filesBloc,
                          setPath: widget.setPath,
                          favoritesView: widget.mimeFilter.favoritesOnly,
                        ),
                      ),
                      // Keep the active sort choices available alongside the current folder path.
                      IconButton(
                        tooltip: FilesLocalizations.of(context).optionsFilesSortProperty,
                        icon: const Icon(Icons.sort),
                        onPressed: () => _showSortDialog(context),
                      ),
                    ],
                  ),
              ],
              topScrollingChildren: [
                ...?uploadingTaskTiles,
              ],
            );
          },
        ),
      ),
    );
  }

  void clearSelection() {
    selection?.clear();
  }

  void _onSelectionChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _showSortDialog(BuildContext context) => showDialog<void>(
        context: context,
        // Use the shared dialog wrapper so the sort picker follows Neon dialog styling and sizing.
        builder: (dialogContext) => NeonDialog(
          automaticallyShowCancel: false,
          title: Text(FilesLocalizations.of(dialogContext).optionsFilesSortProperty),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final property in options.filesSortPropertyOption.values.keys)
                  for (final order in options.filesSortBoxOrderOption.values.keys)
                    RadioListTile<(FilesSortProperty, SortBoxOrder)>.adaptive(
                      // Treat property and order as one radio choice while persisting them separately.
                      value: (property, order),
                      groupValue: (
                        options.filesSortPropertyOption.value,
                        options.filesSortBoxOrderOption.value,
                      ),
                      title: Text(_sortLabel(dialogContext, property, order)),
                      onChanged: (sort) {
                        if (sort == null) {
                          return;
                        }
                        options.filesSortPropertyOption.value = sort.$1;
                        options.filesSortBoxOrderOption.value = sort.$2;
                        Navigator.of(dialogContext).pop();
                      },
                    ),
              ],
            ),
          ),
          actions: [
            // Provide an explicit dismissal action on every platform.
            NeonDialogAction(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(NeonLocalizations.of(dialogContext).actionCancel),
            ),
          ],
        ),
      );

  String _sortLabel(BuildContext context, FilesSortProperty property, SortBoxOrder order) {
    final localizations = FilesLocalizations.of(context);
    return switch ((property, order)) {
      (FilesSortProperty.name, SortBoxOrder.ascending) => localizations.filesSortNameAscending,
      (FilesSortProperty.name, SortBoxOrder.descending) => localizations.filesSortNameDescending,
      (FilesSortProperty.modifiedDate, SortBoxOrder.ascending) => localizations.filesSortModifiedAscending,
      (FilesSortProperty.modifiedDate, SortBoxOrder.descending) => localizations.filesSortModifiedDescending,
      (FilesSortProperty.size, SortBoxOrder.ascending) => localizations.filesSortSizeAscending,
      (FilesSortProperty.size, SortBoxOrder.descending) => localizations.filesSortSizeDescending,
      (FilesSortProperty.isFolder, _) => throw StateError('Folder grouping is not a user-selectable sort property.'),
    };
  }

  Future<bool> handleFileInNeon(List<webdav.WebDavFile> sorted, webdav.WebDavFile file) async {
    final capability = NeonProvider.of<AppsBloc>(context).handleAppCapability(
      context,
      ImageViewerCapability.fromFile(
        file: file,
        files: sorted,
        // Keep the image viewer in sync with the current browser query.
        filesStream: bloc.files,
        sortFiles: (files) {
          // Preserve the active file-browser sort policy in the refreshed image list.
          filesSortBox.sortList(
            files,
            (property: options.filesSortPropertyOption.value, order: options.filesSortBoxOrderOption.value),
          );
          return files;
        },
      ),
    );
    // If capability is null, either the file is not an image, or ther is no handler for the capability.
    // In both cases we should return false to allow the default behavior of opening the file in Neon.
    if (capability != null) {
      await capability;
      return true;
    }
    return false;
  }

  Iterable<Widget> buildUploadTasks(BuiltList<FilesUploadTask> tasks, List<webdav.WebDavFile> files) sync* {
    for (final task in tasks) {
      // in case of long uploads, user could navigate to another folder
      if (task.uri.parent != widget.uri) {
        continue;
      }

      yield FileListTile(
        bloc: widget.filesBloc,
        browserBloc: bloc,
        details: FileDetails.fromUploadTask(
          task: task,
        ),
        setPath: widget.setPath,
      );
    }
  }
}
