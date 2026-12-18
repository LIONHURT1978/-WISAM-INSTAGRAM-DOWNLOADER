import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const WisamDownloaderApp());

class WisamDownloaderApp extends StatelessWidget {
  const WisamDownloaderApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'WISAM Instagram',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF101116),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE1306C),
            brightness: Brightness.dark,
            surface: const Color(0xFF1B1D25),
          ),
          useMaterial3: true,
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF20222B),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        home: const HomePage(),
      );
}

class SavedInstagramLink {
  const SavedInstagramLink({required this.url, required this.kind});
  final String url;
  final String kind;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _linkController = TextEditingController();
  final List<SavedInstagramLink> _savedLinks = [];
  int _selectedTab = 0;
  bool _ready = false;
  bool _savingMedia = false;
  int _savedMediaCount = 0;

  static const _tabs = ['منشور', 'قصة', 'ريلز'];

  @override
  void initState() {
    super.initState();
    _loadLinks();
  }

  Future<void> _loadLinks() async {
    final prefs = await SharedPreferences.getInstance();
    final items = prefs.getStringList('saved_instagram_links') ?? [];
    if (!mounted) return;
    setState(() {
      _savedLinks
        ..clear()
        ..addAll(items.map((value) {
          final parts = value.split('|');
          return SavedInstagramLink(
            url: parts.first,
            kind: parts.length > 1 ? parts.last : 'منشور',
          );
        }));
      _ready = true;
    });
  }

  Future<void> _persistLinks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'saved_instagram_links',
      _savedLinks.map((item) => '${item.url}|${item.kind}').toList(),
    );
  }

  Future<void> _openUrl(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openInstagram() => _openUrl('https://www.instagram.com/');

  Future<void> _openDataDownload() =>
      _openUrl('https://www.instagram.com/download/request/');

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _saveLink() {
    final value = _linkController.text.trim();
    final uri = Uri.tryParse(value);
    final valid = uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        (uri.host == 'instagram.com' ||
            uri.host == 'www.instagram.com' ||
            uri.host.endsWith('.instagram.com'));
    if (!valid) {
      _showMessage('أدخل رابطاً صحيحاً من Instagram');
      return;
    }
    if (_savedLinks.any((item) => item.url == value)) {
      _showMessage('هذا الرابط محفوظ مسبقاً');
      return;
    }
    setState(() {
      _savedLinks.insert(
        0,
        SavedInstagramLink(url: value, kind: _tabs[_selectedTab]),
      );
      _linkController.clear();
    });
    _persistLinks();
    _showMessage('تم حفظ الرابط على هذا الهاتف');
  }

  Future<void> _removeLink(int index) async {
    setState(() => _savedLinks.removeAt(index));
    await _persistLinks();
  }

  Future<void> _pickAndSaveMedia() async {
    if (_savingMedia) return;
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.media,
        allowMultiple: true,
        withData: false,
      );
      if (result == null || result.files.isEmpty) return;

      setState(() => _savingMedia = true);
      var saved = 0;
      var failed = 0;
      for (final item in result.files) {
        final path = item.path;
        if (path == null) {
          failed++;
          continue;
        }
        final file = File(path);
        if (!await file.exists()) {
          failed++;
          continue;
        }
        final extension = item.extension?.toLowerCase() ?? '';
        try {
          if (['jpg', 'jpeg', 'png', 'webp', 'heic', 'gif']
              .contains(extension)) {
            await Gal.putImage(path);
            saved++;
          } else if (['mp4', 'mov', 'm4v', '3gp', 'mkv', 'webm']
              .contains(extension)) {
            await Gal.putVideo(path);
            saved++;
          } else {
            failed++;
          }
        } catch (_) {
          failed++;
        }
      }
      if (!mounted) return;
      setState(() {
        _savedMediaCount += saved;
        _savingMedia = false;
      });
      _showMessage(
        'تم حفظ $saved ملف في معرض الهاتف'
        '${failed > 0 ? '، تعذر حفظ $failed ملف' : ''}',
      );
    } catch (error) {
      if (mounted) setState(() => _savingMedia = false);
      _showMessage('تعذر اختيار الملفات أو حفظها: $error');
    }
  }

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

  Widget _sectionTitle(String value) => Text(
        value,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'WISAM INSTAGRAM',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            IconButton(
              tooltip: 'فتح Instagram الرسمي',
              onPressed: _openInstagram,
              icon: const Icon(Icons.open_in_new_rounded),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF833AB4),
                      Color(0xFFE1306C),
                      Color(0xFFF77737),
                    ],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.camera_alt_rounded,
                        size: 34, color: Colors.white),
                    SizedBox(height: 18),
                    Text(
                      'WISAM Media Saver',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'احفظ الصور والفيديوهات التي تملكها أو لديك إذن بحفظها في معرض هاتفك بسهولة.',
                      style: TextStyle(color: Colors.white, height: 1.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _openInstagram,
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('فتح Instagram الرسمي'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE1306C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1D25),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle('حفظ الصور والفيديوهات في المعرض'),
                    const SizedBox(height: 8),
                    const Text(
                      'بعد حفظ ملف مسموح به على هاتفك، اختره هنا ليُنسخ إلى معرض الصور والفيديوهات. لا يتم رفع الملفات إلى أي خادم.',
                      style: TextStyle(color: Colors.white70, height: 1.55),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: _savingMedia ? null : _pickAndSaveMedia,
                        icon: _savingMedia
                            ? const SizedBox(
                                width: 19,
                                height: 19,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.add_photo_alternate_outlined),
                        label: Text(_savingMedia
                            ? 'جارٍ الحفظ...'
                            : 'اختيار ملفات وحفظها في المعرض'),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF276B58),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'تم حفظ $_savedMediaCount ملفاً خلال هذه الجلسة',
                      style: const TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _sectionTitle('حفظ روابط Instagram'),
              const SizedBox(height: 10),
              TextField(
                controller: _linkController,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  hintText: 'https://www.instagram.com/p/...',
                  hintStyle: TextStyle(color: Colors.white38),
                  prefixIcon: Icon(Icons.link_rounded),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: List.generate(_tabs.length, (index) {
                  final selected = _selectedTab == index;
                  final icons = [
                    Icons.grid_on_rounded,
                    Icons.circle_outlined,
                    Icons.play_circle_outline_rounded,
                  ];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: index == 2 ? 0 : 7,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(13),
                        onTap: () => setState(() => _selectedTab = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF3A2030)
                                : const Color(0xFF1B1D25),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: selected
                                  ? const Color(0xFFE1306C)
                                  : Colors.white10,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                icons[index],
                                color: selected
                                    ? const Color(0xFFFF6B9A)
                                    : Colors.white70,
                              ),
                              const SizedBox(height: 5),
                              Text(_tabs[index]),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: _saveLink,
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('حفظ الرابط في مكتبتي'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF292B35),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: _sectionTitle('مكتبتي المحفوظة')),
                  Text(
                    '${_savedLinks.length} رابط',
                    style: const TextStyle(color: Colors.white54),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (!_ready)
                const Center(child: CircularProgressIndicator())
              else if (_savedLinks.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1D25),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: const Text(
                    'لا توجد روابط محفوظة بعد.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60),
                  ),
                )
              else
                ...List.generate(_savedLinks.length, (index) {
                  final item = _savedLinks[index];
                  return Card(
                    color: const Color(0xFF1B1D25),
                    margin: const EdgeInsets.only(bottom: 9),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFF3A2030),
                        child: Icon(Icons.link, color: Color(0xFFFF6B9A)),
                      ),
                      title: Text(item.kind),
                      subtitle: Text(
                        item.url,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                      ),
                      onTap: () => _openUrl(item.url),
                      trailing: IconButton(
                        tooltip: 'حذف الرابط',
                        onPressed: () => _removeLink(index),
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.redAccent),
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1D25),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.backup_outlined,
                            color: Color(0xFF68D6A5)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'نسخة بيانات حسابك',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'يمكنك طلب نسخة بياناتك من Instagram، ثم اختيار الصور والفيديوهات التي تريد حفظها في المعرض من أداة اختيار الملفات.',
                      style: TextStyle(color: Colors.white70, height: 1.55),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _openDataDownload,
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('طلب نسخة بياناتي'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, color: Color(0xFF68D6A5)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'الخصوصية: لا نطلب كلمة مرور Instagram أو رمز التحقق ولا نقرأ جلسة تسجيل الدخول. الملفات المختارة تُحفظ محلياً في معرض الهاتف. لا يستطيع التطبيق جلب قصص المتابعين تلقائياً، خصوصاً الحسابات الخاصة.',
                      style: TextStyle(color: Colors.white54, height: 1.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'WISAM APPS • الإصدار 1.2',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
