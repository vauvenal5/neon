import 'package:files_app/src/blocs/files.dart';
import 'package:files_app/src/models/file_details.dart';
import 'package:files_app/src/utils/task.dart';
import 'package:flutter/material.dart';
import 'package:neon_framework/models.dart';
import 'package:neon_framework/theme.dart';
import 'package:neon_framework/utils.dart';
import 'package:neon_framework/widgets.dart';
import 'package:nextcloud/core.dart' as core;

class FilePreview extends StatelessWidget {
  const FilePreview({
    required this.bloc,
    required this.details,
    this.size = const Size.square(largeIconSize),
    this.color,
    this.preserveAspectRatio = false,
    this.blurHashSize,
    super.key,
  });

  final FilesBloc bloc;
  final FileDetails details;
  final Size size;
  final Color? color;

  /// Whether the server should preserve the source image proportions in its preview response.
  final bool preserveAspectRatio;

  /// Optional dimensions for the blur hash, independent of [size].
  final Size? blurHashSize;

  @override
  Widget build(BuildContext context) {
    Widget icon = Center(
      child: StreamBuilder(
        stream: bloc.downloadTasks.where((task) => task != null && task.uri == details.uri),
        initialData: bloc.getTask(details.uri),
        builder: (context, task) {
          return task.hasData ? _buildProgressIndicator(context, task.data!) : _buildPreview(context);
        },
      ),
    );

    return SizedBox.fromSize(
      size: size,
      child: icon,
    );
  }

  Widget _buildPreview(BuildContext context) {
    final color = this.color ?? Theme.of(context).colorScheme.primary;

    Widget child;
    if (details.isDirectory) {
      child = Icon(
        AdaptiveIcons.folder,
        color: color,
        size: size.shortestSide,
      );
    } else {
      child = FilePreviewImage(
        file: details,
        size: size,
        pixelRatio: MediaQuery.of(context).devicePixelRatio,
        account: NeonProvider.of<Account>(context),
        preserveAspectRatio: preserveAspectRatio,
        blurHashSize: blurHashSize,
      );
    }

    return child;
  }

  Widget _buildProgressIndicator(BuildContext context, FilesTask task) {
    return StreamBuilder(
      stream: task.progress,
      builder: (context, progress) => progress.hasData && progress.data == 1.0
          ? _buildPreview(context)
          : NeonCircularProgressIndicator(
              iconData: switch (task) {
                FilesUploadTask() => Icons.upload,
                FilesRefetchTask() => Icons.refresh,
                FilesDownloadTask() => Icons.download,
              },
              progress: progress.data,
            ),
    );
  }
}

class FilePreviewImage extends NeonApiImage {
  factory FilePreviewImage({
    required FileDetails file,
    required Size size,
    required double pixelRatio,
    required Account account,
    bool preserveAspectRatio = true,
    Size? blurHashSize,
  }) {
    // Request enough source pixels for the device while keeping the widget's logical size unchanged.
    final width = (size.width * pixelRatio).toInt();
    final height = (size.height * pixelRatio).toInt();

    return FilePreviewImage._(
      file: file,
      size: size,
      width: width,
      height: height,
      account: account,
      preserveAspectRatio: preserveAspectRatio,
      blurHashSize: blurHashSize,
    );
  }

  FilePreviewImage._({
    required FileDetails file,
    required Size super.size,
    required int width,
    required int height,
    required super.account,
    required bool preserveAspectRatio,
    required super.blurHashSize,
  }) : super(
          getRequest: (client) => client.core.preview.$getPreview_Request(
            file: file.uri.path,
            x: width,
            y: height,
            mimeFallback: core.PreviewGetPreviewMimeFallback.$1,
            // Select server-side aspect handling from the Photos preview setting.
            a: preserveAspectRatio ? core.PreviewGetPreviewA.$1 : core.PreviewGetPreviewA.$0,
          ),
          etag: file.etag,
          expires: null,
          isSvgHint: file.mimeType?.contains('svg') ?? false,
          blurHash: file.blurHash,
          // Recreate the request state when the aspect-ratio setting changes.
          key: ValueKey((width, height, preserveAspectRatio)),
        );
}
