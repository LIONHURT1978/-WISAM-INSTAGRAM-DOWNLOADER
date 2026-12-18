import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const WisamDownloaderApp());

class WisamDownloaderApp extends StatelessWidget {
  const WisamDownloaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
}

class SavedInstagramLink {
  const SavedInstagramLink({required this.url, required this.kind});
  final String url;
  final String kind;

  Map<String, String> toMap() => {'url': url, 'kind': kind};
  factory SavedInstagramLink.fromMap(Map<String, dynamic> map) =>
      SavedInstagramLink(url: map['url'] as String, kind: map['kind'] as String);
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

  void _saveLink() {
    final value = _linkController.text.trim();
    final uri = Uri.tryParse(value);
    final valid = uri != null &&
        uri.scheme.startsWith('http') &&
        (uri.host == 'instagram.com' ||
            uri.host == 'www.instagram.com' ||
            uri.host.endsWith('.instagram.com'));
    if (!valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل رابطاً صحيحاً من Instagram')),
      );
      return;
    }
    if (_savedLinks.any((item) => item.url == value)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('هذا الرابط محفوظ مسبقاً')),
      );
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الرابط على هذا الهاتف')),
    );
  }

  Future<void> _removeLink(int index) async {
    setState(() => _savedLinks.removeAt(index));
    await _persistLinks();
  }

  @override
  void dispose() {
    _linkController.dispose();
    super.dispose();
  }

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
                      'مكتبتك الشخصية',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'احفظ روابط منشوراتك ومقاطعك ونظّمها على هاتفك، مع بقاء حسابك الشخصي كما هو.',
                      style: TextStyle(color: Colors.white, height: 1.6),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _openInstagram,
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('فتح Instagram وتسجيل الدخول'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE1306C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'أضف رابطاً إلى مكتبتك',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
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
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: _saveLink,
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('حفظ في مكتبتي'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF292B35),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'مكتبتي المحفوظة',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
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
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1D25),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.bookmarks_outlined,
                          size: 35, color: Colors.white38),
                      SizedBox(height: 8),
                      Text(
                        'لا توجد روابط محفوظة بعد',
                        style: TextStyle(color: Colors.white70),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'انسخ رابط منشور من Instagram والصقه هنا.',
                        style: TextStyle(color: Colors.white38),
                        textAlign: TextAlign.center,
                      ),
                    ],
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
                        child: Icon(Icons.photo_library_outlined,
                            color: Color(0xFFFF6B9A)),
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
                            'استيراد نسخة بيانات Instagram',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'يمكنك طلب نسخة من صورك وفيديوهاتك من Instagram. سنضيف في التحديث القادم أداة لاستيراد ملف النسخة وعرض الوسائط محلياً.',
                      style: TextStyle(color: Colors.white70, height: 1.55),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _openDataDownload,
                      icon: const Icon(Icons.open_in_new_rounded),
                      label: const Text('طلب نسخة بياناتي من Instagram'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined,
                      color: Color(0xFF68D6A5)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'الخصوصية: لا نطلب كلمة مرورك أو رمز التحقق. الروابط المحفوظة تبقى محلياً على هذا الهاتف. لا يستطيع التطبيق قراءة القصص أو المنشورات الخاصة تلقائياً من حساب شخصي عبر واجهة Meta الرسمية.',
                      style: TextStyle(color: Colors.white54, height: 1.5),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'WISAM APPS • الإصدار 1.1',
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
