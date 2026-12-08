import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../models/diary.dart';
import '../providers/diary_provider.dart';
import '../widgets/diary_card.dart';

class DiaryFormScreen extends StatefulWidget {
  final Diary? diary;
  const DiaryFormScreen({super.key, this.diary});
  @override
  State<DiaryFormScreen> createState() => _DiaryFormScreenState();
}

class _DiaryFormScreenState extends State<DiaryFormScreen> {
  final keyForm = GlobalKey<FormState>();
  late final TextEditingController title, destination, description;
  late DateTime start, end;
  late String category;
  late int rating;
  String? photo;
  XFile? selected;
  bool saving = false;
  @override
  void initState() {
    super.initState();
    final d = widget.diary;
    title = TextEditingController(text: d?.title);
    destination = TextEditingController(text: d?.destination);
    description = TextEditingController(text: d?.description);
    start = d?.start ?? DateTime.now();
    end = d?.end ?? start;
    category = d?.category ?? categories.first;
    rating = d?.rating ?? 5;
    photo = d?.imagePath;
  }

  @override
  void dispose() {
    title.dispose();
    destination.dispose();
    description.dispose();
    super.dispose();
  }

  Future<void> pickDate(bool first) async {
    final date = await showDatePicker(
      context: context,
      initialDate: first ? start : end,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    setState(() {
      if (first) {
        start = date;
        if (end.isBefore(start)) end = start;
      } else {
        end = date;
      }
    });
  }

  Future<void> pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (file != null && mounted)
        setState(() {
          selected = file;
          photo = file.path;
        });
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not select photo.')),
        );
    }
  }

  Future<void> save() async {
    if (!keyForm.currentState!.validate()) return;
    if (DateUtils.dateOnly(end).isBefore(DateUtils.dateOnly(start))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date must not precede start date.')),
      );
      return;
    }
    final provider = context.read<DiaryProvider>();
    setState(() => saving = true);
    String? copied;
    try {
      var persistent = photo;
      if (selected != null) {
        final dir = await getApplicationDocumentsDirectory();
        final folder = Directory(p.join(dir.path, 'diary_photos'));
        await folder.create(recursive: true);
        persistent = p.join(
          folder.path,
          '${DateTime.now().microsecondsSinceEpoch}${p.extension(selected!.path)}',
        );
        await selected!.saveTo(persistent);
        copied = persistent;
      }
      await provider.save(
        Diary(
          id: widget.diary?.id,
          title: title.text.trim(),
          destination: destination.text.trim(),
          description: description.text.trim(),
          category: category,
          start: DateUtils.dateOnly(start),
          end: DateUtils.dateOnly(end),
          rating: rating,
          imagePath: persistent,
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (copied != null) {
        try {
          await File(copied).delete();
        } catch (_) {}
      }
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save diary. Please retry.')),
        );
      }
    }
  }

  Widget field(
    TextEditingController controller,
    String label, {
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      maxLines: lines,
      decoration: InputDecoration(labelText: label),
      validator: (v) =>
          v == null || v.trim().isEmpty ? '$label is required' : null,
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.diary == null ? 'Add diary' : 'Edit diary'),
    ),
    body: SafeArea(
      child: Form(
        key: keyForm,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            InkWell(
              onTap: saving ? null : pickPhoto,
              child: DiaryPhoto(path: photo, height: 180),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: saving ? null : pickPhoto,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose photo'),
                ),
                if (photo != null)
                  TextButton(
                    onPressed: saving
                        ? null
                        : () => setState(() {
                            photo = null;
                            selected = null;
                          }),
                    child: const Text('Remove'),
                  ),
              ],
            ),
            field(title, 'Trip title'),
            field(destination, 'Destination'),
            DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: saving ? null : (v) => setState(() => category = v!),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: saving ? null : () => pickDate(true),
                    child: Text(
                      'Start\n${DateFormat.yMMMd().format(start)}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: saving ? null : () => pickDate(false),
                    child: Text(
                      'End\n${DateFormat.yMMMd().format(end)}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            field(description, 'Your story', lines: 5),
            const Text('Rate your experience'),
            Wrap(
              children: List.generate(
                5,
                (i) => IconButton(
                  tooltip: '${i + 1} stars',
                  onPressed: saving
                      ? null
                      : () => setState(() => rating = i + 1),
                  icon: Icon(
                    i < rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: Colors.amber,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: saving ? null : save,
              child: Text(saving ? 'Saving…' : 'Save diary'),
            ),
          ],
        ),
      ),
    ),
  );
}
