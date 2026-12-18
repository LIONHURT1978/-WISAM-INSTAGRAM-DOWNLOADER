import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const WisamDownloaderApp());

class WisamDownloaderApp extends StatelessWidget {
  const WisamDownloaderApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF101116);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WISAM Instagram Downloader',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _linkController = TextEditingController();
  int _selectedTab = 0;
  bool _loading = false;

  static const _tabs = ['المنشورات', 'القصص', 'ريلز'];

  Future<void> _openInstagram() async {
    final uri = Uri.tryParse('https://www.instagram.com/');
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _submitLink() {
    final value = _linkController.text.trim();
    final uri = Uri.tryParse(value);
    final valid = uri != null &&
        (uri.host == 'instagram.com' ||
            uri.host == 'www.instagram.com' ||
            uri.host.endsWith('.instagram.com'));
    if (!valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إدخال رابط صحيح من Instagram')),
      );
      return;
    }
    setState(() => _loading = true);
    Future<void>.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('سيتم تفعيل جلب المحتوى بعد إعداد ربط Meta الرسمي وصلاحيات الحساب.'),
        ),
      );
    });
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
          title: const Text('WISAM INSTAGRAM', style: TextStyle(fontWeight: FontWeight.w800)),
          centerTitle: false,
          actions: [
            IconButton(
              tooltip: 'فتح Instagram',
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
                    colors: [Color(0xFF833AB4), Color(0xFFE1306C), Color(0xFFF77737)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.camera_alt_rounded, size: 34, color: Colors.white),
                    SizedBox(height: 18),
                    Text('محتواك في مكان واحد', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 7),
                    Text('إدارة الروابط والمحتوى المسموح لك بالوصول إليه من حسابك الشخصي.', style: TextStyle(color: Colors.white, height: 1.5)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text('رابط Instagram', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextField(
                controller: _linkController,
                textDirection: TextDirection.ltr,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  hintText: 'https://www.instagram.com/username/',
                  hintStyle: TextStyle(color: Colors.white38),
                  prefixIcon: Icon(Icons.link_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: _loading ? null : _submitLink,
                  icon: _loading
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.search_rounded),
                  label: Text(_loading ? 'جارٍ التحقق...' : 'متابعة الرابط'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFE1306C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                ),
              ),
              const SizedBox(height: 26),
              const Text('اختر نوع المحتوى', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: List.generate(_tabs.length, (index) {
                  final selected = _selectedTab == index;
                  final icons = [Icons.grid_on_rounded, Icons.circle_outlined, Icons.play_circle_outline_rounded];
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(end: index == 2 ? 0 : 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(15),
                        onTap: () => setState(() => _selectedTab = index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 4),
                          decoration: BoxDecoration(
                            color: selected ? const Color(0xFF3A2030) : const Color(0xFF1B1D25),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: selected ? const Color(0xFFE1306C) : Colors.white10),
                          ),
                          child: Column(
                            children: [
                              Icon(icons[index], color: selected ? const Color(0xFFFF6B9A) : Colors.white70),
                              const SizedBox(height: 7),
                              Text(_tabs[index], style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1D25),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white10),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.shield_outlined, color: Color(0xFF68D6A5)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'الخصوصية أولاً: لن يطلب التطبيق كلمة مرور Instagram ولن يتجاوز إعدادات الخصوصية. جلب المحتوى والتنزيل سيعملان فقط عبر الطرق الرسمية والمحتوى الذي تملك صلاحية الوصول إليه.',
                        style: TextStyle(color: Colors.white70, height: 1.55),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text('WISAM APPS • الإصدار 1.0', style: TextStyle(color: Colors.white38, fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
