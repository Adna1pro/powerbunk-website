import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

Future<String?> pickCleanPhoto(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context, backgroundColor: Colors.white, showDragHandle: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheetContext) => SafeArea(child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Add photo', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 20, fontWeight: FontWeight.w600, color: const Color(0xFF0A0A0A))),
        const SizedBox(height: 12),
        for (final item in [ImageSource.camera, ImageSource.gallery])
          ListTile(contentPadding: EdgeInsets.zero, leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFFF4F4F4), borderRadius: BorderRadius.circular(10)), child: Icon(item == ImageSource.camera ? Icons.photo_camera_outlined : Icons.photo_library_outlined, color: const Color(0xFF0A0A0A))), title: Text(item == ImageSource.camera ? 'Take a photo' : 'Choose from gallery', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14, fontWeight: FontWeight.w500)), onTap: () => Navigator.pop(sheetContext, item)),
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.close), title: Text('Cancel', style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 14)), onTap: () => Navigator.pop(sheetContext)),
      ]),
    )),
  );
  if (source == null || !context.mounted) return null;
  try {
    final file = await ImagePicker().pickImage(source: source, imageQuality: 70, maxWidth: 1080);
    return file?.path;
  } catch (_) {
    if (context.mounted) ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('Unable to open photos. Please try again.', style: TextStyle(fontFamily: 'PlusJakartaSans', ))));
    return null;
  }
}
