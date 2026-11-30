import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;

/// A compact file badge shared by the transfer queue and its file details.
class FileTypeIcon extends StatelessWidget {
  const FileTypeIcon(
    this.name, {
    super.key,
    this.size = 44,
    this.folder = false,
  });

  final String name;
  final double size;
  final bool folder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final type = folder ? _FileType.folder : _FileType.forName(name);
    final dark = scheme.brightness == Brightness.dark;
    final color = type == _FileType.other
        ? scheme.onSurfaceVariant
        : (dark ? Color.lerp(type.color, Colors.white, .34)! : type.color);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color.withValues(alpha: dark ? .16 : .105),
          borderRadius: BorderRadius.circular(size * .26),
        ),
        child: folder
            ? Icon(Icons.folder_rounded, size: size * .57, color: color)
            : SizedBox(
                width: size * .46,
                height: size * .57,
                child: CustomPaint(
                  painter: _FoldedPage(color),
                  child: Align(
                    alignment: const Alignment(0, .48),
                    child: Icon(
                      type.symbol,
                      size: size * .31,
                      color: dark ? scheme.surface : Colors.white,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

enum _FileType {
  image(Icons.landscape_rounded, Color(0xff7564c1)),
  video(Icons.play_arrow_rounded, Color(0xff348a74)),
  audio(Icons.music_note_rounded, Color(0xffb85e88)),
  archive(Icons.view_agenda_rounded, Color(0xffb57a35)),
  pdf(Icons.picture_as_pdf_rounded, Color(0xffc06353)),
  document(Icons.subject_rounded, Color(0xff527ea8)),
  sheet(Icons.grid_on_rounded, Color(0xff41846a)),
  slides(Icons.slideshow_rounded, Color(0xffc47442)),
  code(Icons.code_rounded, Color(0xff538b9e)),
  application(Icons.widgets_rounded, Color(0xff7776a8)),
  torrent(Icons.share_rounded, Color(0xff438778)),
  folder(Icons.folder_rounded, Color(0xffb28a41)),
  other(Icons.horizontal_rule_rounded, Color(0xff77777e));

  const _FileType(this.symbol, this.color);
  final IconData symbol;
  final Color color;

  static _FileType forName(String name) {
    final extension = path.extension(name.replaceAll('\\', '/')).toLowerCase();
    return switch (extension) {
      '.png' ||
      '.jpg' ||
      '.jpeg' ||
      '.webp' ||
      '.gif' ||
      '.bmp' ||
      '.svg' ||
      '.tif' ||
      '.tiff' ||
      '.avif' ||
      '.heic' ||
      '.heif' ||
      '.arw' ||
      '.cr2' ||
      '.cr3' ||
      '.nef' ||
      '.dng' ||
      '.raf' ||
      '.raw' ||
      '.psd' => image,
      '.mp4' ||
      '.m4v' ||
      '.mkv' ||
      '.mov' ||
      '.avi' ||
      '.webm' ||
      '.wmv' ||
      '.flv' ||
      '.m2ts' ||
      '.mpg' ||
      '.mpeg' => video,
      '.mp3' ||
      '.wav' ||
      '.flac' ||
      '.aac' ||
      '.m4a' ||
      '.ogg' ||
      '.opus' ||
      '.aiff' ||
      '.wma' ||
      '.alac' => audio,
      '.zip' ||
      '.rar' ||
      '.7z' ||
      '.tar' ||
      '.gz' ||
      '.bz2' ||
      '.xz' ||
      '.tgz' ||
      '.zst' => archive,
      '.pdf' => pdf,
      '.txt' ||
      '.rtf' ||
      '.doc' ||
      '.docx' ||
      '.odt' ||
      '.md' ||
      '.epub' ||
      '.mobi' ||
      '.srt' ||
      '.ass' => document,
      '.xls' || '.xlsx' || '.ods' || '.csv' || '.numbers' => sheet,
      '.ppt' || '.pptx' || '.odp' || '.key' => slides,
      '.json' ||
      '.xml' ||
      '.yaml' ||
      '.yml' ||
      '.dart' ||
      '.js' ||
      '.ts' ||
      '.html' ||
      '.css' ||
      '.py' ||
      '.rs' ||
      '.go' ||
      '.sh' => code,
      '.dmg' ||
      '.pkg' ||
      '.exe' ||
      '.msi' ||
      '.deb' ||
      '.rpm' ||
      '.apk' ||
      '.iso' ||
      '.appimage' => application,
      '.torrent' => torrent,
      _ => other,
    };
  }
}

class _FoldedPage extends CustomPainter {
  const _FoldedPage(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fold = w * .38;
    final radius = w * .14;
    final page = Path()
      ..moveTo(radius, 0)
      ..lineTo(w - fold, 0)
      ..lineTo(w, fold)
      ..lineTo(w, h - radius)
      ..quadraticBezierTo(w, h, w - radius, h)
      ..lineTo(radius, h)
      ..quadraticBezierTo(0, h, 0, h - radius)
      ..lineTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..close();
    canvas.drawPath(page, Paint()..color = color);
    final corner = Path()
      ..moveTo(w - fold, 0)
      ..lineTo(w, fold)
      ..lineTo(w - fold + radius, fold)
      ..quadraticBezierTo(w - fold, fold, w - fold, fold - radius)
      ..close();
    canvas.drawPath(
      corner,
      Paint()..color = Colors.white.withValues(alpha: .42),
    );
  }

  @override
  bool shouldRepaint(_FoldedPage oldDelegate) => color != oldDelegate.color;
}
