import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../models/diary.dart';
import '../providers/diary_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/diary_card.dart';
import '../widgets/glass_container.dart';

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
    final rawCategory = d?.category;
    category = (rawCategory != null && categories.contains(rawCategory))
        ? rawCategory
        : categories.first;
    rating = (d?.rating ?? 5).clamp(1, 5);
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
      if (file != null && mounted) {
        setState(() {
          selected = file;
          photo = file.path;
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not select photo.')),
        );
      }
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
    IconData? prefixIcon,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: controller,
          maxLines: lines,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 20) : null,
          ),
          validator: (v) =>
              v == null || v.trim().isEmpty ? '$label is required' : null,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<TravelColorTokens>();
    final gradientColors = tokens?.gradientForCategory(category) ??
        const [Color(0xFFE14F08), Color(0xFF6D0E4E), Color(0xFF462969)];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.diary == null ? 'Add Diary' : 'Edit Diary'),
      ),
      body: SafeArea(
        child: Form(
          key: keyForm,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              // Photo preview with fade gradient & glass action overlay
              Stack(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: saving ? null : pickPhoto,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Stack(
                        children: [
                          DiaryPhoto(
                            path: photo,
                            height: 205,
                            fallbackColors: gradientColors,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.65),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    right: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: saving ? null : pickPhoto,
                          child: GlassContainer(
                            borderRadius: 99,
                            blur: 12,
                            tintColor:
                                const Color(0xFF141519).withValues(alpha: 0.65),
                            borderColor: Colors.white.withValues(alpha: 0.25),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            boxShadow: const [],
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.photo_library_outlined,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Choose photo',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (photo != null) ...[
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: saving
                                ? null
                                : () => setState(() {
                                      photo = null;
                                      selected = null;
                                    }),
                            child: GlassContainer(
                              borderRadius: 99,
                              blur: 12,
                              tintColor: (tokens?.thunderbird ??
                                      const Color(0xFFB31A15))
                                  .withValues(alpha: 0.8),
                              borderColor: Colors.white.withValues(alpha: 0.25),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              boxShadow: const [],
                              child: const Text(
                                'Remove',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              field(title, 'Trip title', prefixIcon: Icons.title_rounded),
              field(
                destination,
                'Destination',
                prefixIcon: Icons.place_outlined,
              ),

              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_outlined, size: 20),
                ),
                items: categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: saving ? null : (v) => setState(() => category = v!),
              ),
              const SizedBox(height: 14),

              // Date Range Pickers
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: saving ? null : () => pickDate(true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: tokens?.subtleBorder ?? Colors.black12,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: tokens?.trinidad ?? const Color(0xFFE14F08),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Start',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    DateFormat.yMMMd().format(start),
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: saving ? null : () => pickDate(false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: tokens?.subtleBorder ?? Colors.black12,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_available_rounded,
                              size: 16,
                              color: tokens?.victoria ?? const Color(0xFF4A4F9E),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'End',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    DateFormat.yMMMd().format(end),
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              field(description, 'Your story', lines: 5),

              // Rating Container
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: tokens?.subtleBorder ?? Colors.black12,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Rate experience',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: List.generate(
                        5,
                        (i) => IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          tooltip: '${i + 1} stars',
                          onPressed: saving
                              ? null
                              : () => setState(() => rating = i + 1),
                          icon: Icon(
                            i < rating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: tokens?.pizazz ?? const Color(0xFFFA9203),
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Signature Gradient Save CTA
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [
                      tokens?.trinidad ?? const Color(0xFFE14F08),
                      tokens?.roseBudCherry ?? const Color(0xFF6D0E4E),
                      tokens?.jacarta ?? const Color(0xFF462969),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (tokens?.trinidad ?? const Color(0xFFE14F08))
                          .withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    disabledForegroundColor: Colors.white70,
                    shadowColor: Colors.transparent,
                  ),
                  onPressed: saving ? null : save,
                  child: Text(saving ? 'Saving…' : 'Save diary'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}