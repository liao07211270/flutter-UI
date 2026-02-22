import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

// ----------------------------------------------------------------
// 0. 資料模型與模擬資料庫 (Global Data)
// ----------------------------------------------------------------

class TugRecord {
  final int id;
  final String date;
  final double totalTime;
  final double sitToStand;
  final double walkForward;
  final double turn;
  final double walkBack;
  final double standToSit;
  final String status;
  final String? videoPath; 

  TugRecord({
    required this.id,
    required this.date,
    required this.totalTime,
    required this.sitToStand,
    required this.walkForward,
    required this.turn,
    required this.walkBack,
    required this.standToSit,
    required this.status,
    this.videoPath,
  });
}

class GlobalData {
  static String userName = "廖品丞"; // 依據您的專題報告設定
  static String userId = "412570132";
  static String age = "65";
  static String height = "170";
  static String weight = "65";
  static String injuredSide = "右膝";

  // 模擬歷史資料庫 (更新至 2026 年 2 月)
  static List<TugRecord> historyRecords = [
    TugRecord(id: 1, date: "2026/02/01", totalTime: 15.8, sitToStand: 2.5, walkForward: 3.8, turn: 2.2, walkBack: 4.0, standToSit: 3.3, status: "warning"),
    TugRecord(id: 2, date: "2026/02/05", totalTime: 15.2, sitToStand: 2.4, walkForward: 3.6, turn: 2.1, walkBack: 3.9, standToSit: 3.2, status: "warning"),
    TugRecord(id: 3, date: "2026/02/10", totalTime: 14.5, sitToStand: 2.3, walkForward: 3.5, turn: 2.0, walkBack: 3.8, standToSit: 2.9, status: "normal"),
    TugRecord(id: 4, date: "2026/02/15", totalTime: 13.8, sitToStand: 2.2, walkForward: 3.3, turn: 1.9, walkBack: 3.6, standToSit: 2.8, status: "normal"),
    TugRecord(id: 5, date: "2026/02/19", totalTime: 13.2, sitToStand: 2.1, walkForward: 3.2, turn: 1.8, walkBack: 3.4, standToSit: 2.7, status: "normal"),
  ];

  static TugRecord get latestRecord => historyRecords.last;
}

// ----------------------------------------------------------------
// 1. 主程式入口與路由設定
// ----------------------------------------------------------------

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CV TUG 測試系統',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3B82F6)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF9FAFB),
      ),
      initialRoute: '/login', // 恢復從登入頁面開始
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/preparation': (context) => const CVPreparationScreen(), // 使用新版準備畫面
        '/testing': (context) => const CVTestingScreen(),         // 使用新版測試畫面
        '/history': (context) => const HistoryScreen(),
        '/profile': (context) => const ProfileScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/result') {
          final args = settings.arguments as TugRecord?;
          return MaterialPageRoute(
            builder: (context) => ResultScreen(record: args ?? GlobalData.latestRecord),
          );
        }
        return null;
      },
    );
  }
}

// ----------------------------------------------------------------
// 2. 共用圖表與導航元件 (Widgets)
// ----------------------------------------------------------------

class SimpleTrendChart extends StatelessWidget {
  final List<TugRecord> data;
  const SimpleTrendChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox();
    double maxTime = data.map((e) => e.totalTime).reduce(max);
    double minTime = data.map((e) => e.totalTime).reduce(min);
    double range = maxTime - minTime + 2; 

    return LayoutBuilder(
      builder: (context, constraints) {
        double width = constraints.maxWidth;
        double height = constraints.maxHeight;
        double stepX = width / (data.length - 1 == 0 ? 1 : data.length - 1);

        List<Offset> points = [];
        for (int i = 0; i < data.length; i++) {
          double x = i * stepX;
          double y = height - ((data[i].totalTime - (minTime - 1)) / range) * height;
          points.add(Offset(x, y));
        }

        return Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildGridLine("${maxTime.toStringAsFixed(1)}s"),
                _buildGridLine("${((maxTime+minTime)/2).toStringAsFixed(1)}s"),
                _buildGridLine("${minTime.toStringAsFixed(1)}s"),
              ],
            ),
            CustomPaint(
              size: Size(width, height),
              painter: ChartPainter(points, const Color(0xFF3B82F6)),
            ),
            ...points.asMap().entries.map((entry) {
              return Positioned(
                left: entry.value.dx - 4, top: entry.value.dy - 4,
                child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF3B82F6), shape: BoxShape.circle)),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildGridLine(String label) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(width: 8),
        const Expanded(child: Divider(color: Color(0xFFE5E7EB), thickness: 1)),
      ],
    );
  }
}

class ChartPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;
  ChartPainter(this.points, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final paint = Paint()..color = color..strokeWidth = 3..style = PaintingStyle.stroke;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) path.lineTo(points[i].dx, points[i].dy);
    canvas.drawPath(path, paint);

    final fillPath = Path.from(path)..lineTo(points.last.dx, size.height)..lineTo(points.first.dx, size.height)..close();
    final gradient = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [color.withOpacity(0.3), color.withOpacity(0.0)]);
    final fillPaint = Paint()..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height))..style = PaintingStyle.fill;
    canvas.drawPath(fillPath, fillPaint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  const CustomBottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFEFF6FF),
      onDestinationSelected: (index) {
        if (index == currentIndex) return;
        String routeName = '/home';
        if (index == 1) routeName = '/preparation';
        if (index == 2) routeName = '/history';
        if (index == 3) routeName = '/profile';
        Navigator.pushReplacementNamed(context, routeName);
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), selectedIcon: Icon(Icons.home, color: Color(0xFF3B82F6)), label: '主頁'),
        NavigationDestination(icon: Icon(Icons.camera_alt_outlined), selectedIcon: Icon(Icons.camera_alt, color: Color(0xFF3B82F6)), label: '視覺測試'), // 更換了 Icon
        NavigationDestination(icon: Icon(Icons.history), selectedIcon: Icon(Icons.history, color: Color(0xFF3B82F6)), label: '紀錄'),
        NavigationDestination(icon: Icon(Icons.person), selectedIcon: Icon(Icons.person, color: Color(0xFF3B82F6)), label: '我的'),
      ],
    );
  }
}

// ----------------------------------------------------------------
// 3. 基礎功能畫面 (登入、註冊、首頁、歷史、個人資料、結果)
// ----------------------------------------------------------------

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFEBF8FF), Color(0xFFBEE3F8)])),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Card(
              elevation: 8, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 80, height: 80, decoration: const BoxDecoration(color: Color(0xFF3B82F6), shape: BoxShape.circle), child: const Icon(Icons.visibility, color: Colors.white, size: 48)), // 改為視覺相關 Icon
                    const SizedBox(height: 16),
                    const Text("CV-TUG 測試系統", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                    const Text("非接觸式下肢動作分析平台", style: TextStyle(color: Colors.grey)),
                    const SizedBox(height: 32),
                    TextField(controller: _usernameController, decoration: const InputDecoration(labelText: "帳號", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person_outline))),
                    const SizedBox(height: 16),
                    TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "密碼", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock_outline))),
                    const SizedBox(height: 32),
                    SizedBox(width: double.infinity, height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), onPressed: () => Navigator.pushReplacementNamed(context, '/home'), child: const Text("登入", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
                    const SizedBox(height: 16),
                    SizedBox(width: double.infinity, height: 50, child: OutlinedButton(onPressed: () => Navigator.pushNamed(context, '/register'), style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text("註冊新帳號"))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  void _handleRegister() {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("請填寫完整資訊")));
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("兩次密碼輸入不一致")));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("註冊成功！請重新登入")));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("註冊新帳號")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            const Icon(Icons.person_add, size: 80, color: Color(0xFF3B82F6)),
            const SizedBox(height: 24),
            TextField(controller: _usernameController, decoration: const InputDecoration(labelText: "設定帳號", border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))),
            const SizedBox(height: 16),
            TextField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: "設定密碼", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))),
            const SizedBox(height: 16),
            TextField(controller: _confirmPasswordController, obscureText: true, decoration: const InputDecoration(labelText: "確認密碼", border: OutlineInputBorder(), prefixIcon: Icon(Icons.lock))),
            const SizedBox(height: 32),
            SizedBox(width: double.infinity, height: 50, child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), onPressed: _handleRegister, child: const Text("確認註冊", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
            const SizedBox(height: 16),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("已經有帳號？返回登入"))
          ],
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final latest = GlobalData.latestRecord;
    final count = GlobalData.historyRecords.length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Container(
                width: double.infinity, padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: const Color(0xFF3B82F6), borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("歡迎回來!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 4),
                    Text("${GlobalData.userName} (User: ${GlobalData.userId})", style: const TextStyle(color: Color(0xFFDBEAFE))),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), color: Colors.white,
                child: InkWell(
                  onTap: () => Navigator.pushReplacementNamed(context, '/preparation'),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text("開始視覺辨識測試", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                          Text("點擊開始 CV-TUG 評估", style: TextStyle(color: Colors.grey)),
                        ]),
                        Container(padding: const EdgeInsets.all(12), decoration: const BoxDecoration(color: Color(0xFF3B82F6), shape: BoxShape.circle), child: const Icon(Icons.camera_alt, color: Colors.white, size: 32)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: _buildStatCard("$count", "總測試次數", const Color(0xFF3B82F6))),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatCard("${latest.totalTime}s", "最近成績", const Color(0xFF22C55E))),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 0),
    );
  }

  Widget _buildStatCard(String value, String label, Color valueColor) {
    return Card(
      elevation: 2, color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: valueColor)),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final historyData = GlobalData.historyRecords.reversed.toList();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("歷史趨勢分析", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Container(
                height: 150, padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
                child: SimpleTrendChart(data: GlobalData.historyRecords),
              ),
              const SizedBox(height: 24),
              const Text("詳細紀錄", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: historyData.length,
                  itemBuilder: (context, index) {
                    final record = historyData[index];
                    return Card(
                      color: Colors.white, margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        onTap: () => Navigator.pushNamed(context, '/result', arguments: record),
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(record.date, style: const TextStyle(color: Colors.grey, fontSize: 14)),
                        subtitle: Text("${record.totalTime}秒", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
                        trailing: Icon(record.status == "normal" ? Icons.check_circle : Icons.warning, color: record.status == "normal" ? const Color(0xFF22C55E) : const Color(0xFFEAB308), size: 32),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 2),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  late TextEditingController _nameController;
  late TextEditingController _idController;
  late TextEditingController _ageController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;
  late TextEditingController _injuredController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: GlobalData.userName);
    _idController = TextEditingController(text: GlobalData.userId);
    _ageController = TextEditingController(text: GlobalData.age);
    _heightController = TextEditingController(text: GlobalData.height);
    _weightController = TextEditingController(text: GlobalData.weight);
    _injuredController = TextEditingController(text: GlobalData.injuredSide);
  }

  @override
  void dispose() {
    _nameController.dispose(); _idController.dispose(); _ageController.dispose(); _heightController.dispose(); _weightController.dispose(); _injuredController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      if (_isEditing) {
        GlobalData.userName = _nameController.text;
        GlobalData.userId = _idController.text;
        GlobalData.age = _ageController.text;
        GlobalData.height = _heightController.text;
        GlobalData.weight = _weightController.text;
        GlobalData.injuredSide = _injuredController.text;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("個人資料已更新！")));
      }
      _isEditing = !_isEditing;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("個人資料"), automaticallyImplyLeading: false, actions: [IconButton(onPressed: _toggleEdit, icon: Icon(_isEditing ? Icons.check : Icons.edit, color: _isEditing ? Colors.green : Colors.grey))]),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Container(width: 100, height: 100, decoration: const BoxDecoration(color: Color(0xFFEFF6FF), shape: BoxShape.circle), child: const Icon(Icons.person, size: 60, color: Color(0xFF3B82F6))),
              const SizedBox(height: 16),
              _isEditing ? TextField(controller: _nameController, textAlign: TextAlign.center, decoration: const InputDecoration(labelText: "姓名"), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)) : Text(GlobalData.userName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              _isEditing ? TextField(controller: _idController, textAlign: TextAlign.center, decoration: const InputDecoration(labelText: "使用者 ID")) : Text(GlobalData.userId, style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 32),
              Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(24.0), child: Column(children: [_buildEditableItem("年齡", _ageController, "歲"), const Divider(height: 24), _buildEditableItem("身高", _heightController, "cm"), const Divider(height: 24), _buildEditableItem("體重", _weightController, "kg"), const Divider(height: 24), _buildEditableItem("患側", _injuredController, "")]))),
              const SizedBox(height: 32),
              SizedBox(width: double.infinity, height: 50, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white), onPressed: () => Navigator.pushReplacementNamed(context, '/login'), icon: const Icon(Icons.logout, size: 20), label: const Text("登出系統"))),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }

  Widget _buildEditableItem(String label, TextEditingController controller, String suffix) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: Colors.grey)),
      _isEditing ? SizedBox(width: 100, child: TextField(controller: controller, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F2937)), decoration: InputDecoration(isDense: true, contentPadding: const EdgeInsets.symmetric(vertical: 4), suffixText: suffix.isNotEmpty ? " $suffix" : null))) : Text("${controller.text} $suffix", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F2937))),
    ]);
  }
}

class ResultScreen extends StatelessWidget {
  final TugRecord record;
  const ResultScreen({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("測試結果", style: TextStyle(fontWeight: FontWeight.bold)), leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pushReplacementNamed(context, '/home'))),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity, height: 160,
              decoration: BoxDecoration(color: record.status == "normal" ? const Color(0xFF22C55E) : const Color(0xFFEAB308), borderRadius: BorderRadius.circular(24)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("總測試時間", style: TextStyle(color: Colors.white70)),
                  Text("${record.totalTime}s", style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold, color: Colors.white)),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(record.status == "normal" ? Icons.check_circle : Icons.warning, color: Colors.white, size: 16),
                    const SizedBox(width: 4),
                    Text("測試狀態：${record.status == "normal" ? "正常" : "注意"}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ])
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text("時間分佈視覺化", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 30,
                child: Row(
                  children: [
                    _buildVizBar(record.sitToStand, Colors.blue[300]!, "起"),
                    _buildVizBar(record.walkForward, Colors.green[300]!, "去"),
                    _buildVizBar(record.turn, Colors.orange[300]!, "轉"),
                    _buildVizBar(record.walkBack, Colors.green[300]!, "回"),
                    _buildVizBar(record.standToSit, Colors.purple[300]!, "坐"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text("詳細數據", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  _buildResultRow("起立時間", record.sitToStand, Icons.event_seat),
                  _buildResultRow("前行時間", record.walkForward, Icons.directions_walk),
                  _buildResultRow("轉身時間", record.turn, Icons.refresh),
                  _buildResultRow("返回時間", record.walkBack, Icons.directions_walk),
                  _buildResultRow("坐下時間", record.standToSit, Icons.event_seat),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVizBar(double time, Color color, String label) {
    return Expanded(flex: (time * 10).toInt(), child: Container(color: color, alignment: Alignment.center, child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))));
  }

  Widget _buildResultRow(String label, double time, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8), padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [Icon(icon, color: Colors.grey), const SizedBox(width: 12), Text(label, style: const TextStyle(color: Color(0xFF4B5563)))]),
          Text("${time}s", style: const TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------
// 4. 新系統專屬：視覺校正與即時辨識 (CV Screen)
// ----------------------------------------------------------------

class CVPreparationScreen extends StatefulWidget {
  const CVPreparationScreen({super.key});
  @override
  State<CVPreparationScreen> createState() => _CVPreparationScreenState();
}

class _CVPreparationScreenState extends State<CVPreparationScreen> {
  double turnLineY = 0.2;  // 折返線位置
  double startLineY = 0.8; // 起始線位置

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("環境校正與準備", style: TextStyle(fontWeight: FontWeight.bold)), leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pushReplacementNamed(context, '/home'))),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16), color: const Color(0xFFEFF6FF),
            child: const Row(children: [Icon(Icons.info_outline, color: Color(0xFF3B82F6)), SizedBox(width: 12), Expanded(child: Text("請固定手機，並拖曳畫面中的虛線以對齊「折返點」與「座椅位置」。確保受試者全身入鏡。"))]),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade300, width: 2)),
              child: Stack(
                children: [
                  const Center(child: Text("相機即時畫面預覽 (Camera Preview)", style: TextStyle(color: Colors.white54))),
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.5 * turnLineY, left: 0, right: 0,
                    child: GestureDetector(
                      onVerticalDragUpdate: (details) { setState(() { turnLineY += details.primaryDelta! / 400; }); },
                      child: Container(height: 30, color: Colors.transparent, child: const Divider(color: Colors.redAccent, thickness: 3, indent: 16, endIndent: 16)),
                    ),
                  ),
                  Positioned(top: (MediaQuery.of(context).size.height * 0.5 * turnLineY) - 20, right: 20, child: const Text("3m 折返線", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))),
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.5 * startLineY, left: 0, right: 0,
                    child: GestureDetector(
                      onVerticalDragUpdate: (details) { setState(() { startLineY += details.primaryDelta! / 400; }); },
                      child: Container(height: 30, color: Colors.transparent, child: const Divider(color: Colors.greenAccent, thickness: 3, indent: 16, endIndent: 16)),
                    ),
                  ),
                  Positioned(top: (MediaQuery.of(context).size.height * 0.5 * startLineY) + 10, right: 20, child: const Text("座椅/起始點", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold))),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [_buildCheckItem(Icons.camera_alt, "相機權限: OK", true), _buildCheckItem(Icons.screen_rotation, "手機穩定度: OK", true)]),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: SizedBox(width: double.infinity, height: 56, child: ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF22C55E), foregroundColor: Colors.white), onPressed: () => Navigator.pushReplacementNamed(context, '/testing'), icon: const Icon(Icons.play_arrow), label: const Text("開始視覺辨識測試", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 1),
    );
  }

  Widget _buildCheckItem(IconData icon, String text, bool isOk) {
    return Row(children: [Icon(icon, color: isOk ? Colors.green : Colors.red, size: 20), const SizedBox(width: 8), Text(text, style: const TextStyle(fontWeight: FontWeight.bold))]);
  }
}

class CVTestingScreen extends StatefulWidget {
  const CVTestingScreen({super.key});
  @override
  State<CVTestingScreen> createState() => _CVTestingScreenState();
}

class _CVTestingScreenState extends State<CVTestingScreen> {
  double timeSeconds = 0.0;
  String currentPhase = "準備中 (請就坐)";
  Color phaseColor = Colors.grey;
  Timer? _timer;
  double simulatedPersonY = 0.8; 

  @override
  void initState() {
    super.initState();
    _startSimulatedVisionTracking();
  }

  void _startSimulatedVisionTracking() {
    const period = Duration(milliseconds: 100);
    _timer = Timer.periodic(period, (timer) {
      setState(() {
        timeSeconds += 0.1;
        if (timeSeconds > 1.0 && timeSeconds < 3.0) {
          currentPhase = "起立中 (Sit to Stand)"; phaseColor = Colors.blue; simulatedPersonY -= 0.05; 
        } else if (timeSeconds >= 3.0 && timeSeconds < 6.0) {
          currentPhase = "前行中 (Walk Forward)"; phaseColor = Colors.green; simulatedPersonY -= 0.1;
        } else if (timeSeconds >= 6.0 && timeSeconds < 8.0) {
          currentPhase = "轉身中 (Turning)"; phaseColor = Colors.orange;
        } else if (timeSeconds >= 8.0 && timeSeconds < 11.0) {
          currentPhase = "返回中 (Walk Back)"; phaseColor = Colors.green; simulatedPersonY += 0.1; 
        } else if (timeSeconds >= 11.0 && timeSeconds < 13.0) {
          currentPhase = "坐下中 (Stand to Sit)"; phaseColor = Colors.purple; simulatedPersonY += 0.05;
        } else if (timeSeconds >= 13.0) {
          _timer?.cancel();
          _navigateToResult();
        }
        simulatedPersonY = simulatedPersonY.clamp(0.1, 0.9);
      });
    });
  }

  void _navigateToResult() {
    final newRecord = TugRecord(
      id: GlobalData.historyRecords.length + 1,
      date: "2026/02/20",
      totalTime: double.parse(timeSeconds.toStringAsFixed(1)),
      sitToStand: 2.0, walkForward: 3.0, turn: 2.0, walkBack: 3.0, standToSit: 2.0,
      status: "normal"
    );
    GlobalData.historyRecords.add(newRecord);
    Navigator.pushReplacementNamed(context, '/result', arguments: newRecord);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const Center(child: Text("Camera Stream...", style: TextStyle(color: Colors.white24, fontSize: 24))),
          Positioned(top: MediaQuery.of(context).size.height * 0.2, left: 0, right: 0, child: const Divider(color: Colors.redAccent, thickness: 2)),
          Positioned(top: MediaQuery.of(context).size.height * 0.8, left: 0, right: 0, child: const Divider(color: Colors.greenAccent, thickness: 2)),
          Positioned(
            top: MediaQuery.of(context).size.height * simulatedPersonY, left: MediaQuery.of(context).size.width * 0.45,
            child: Column(children: [const Icon(Icons.accessibility_new, color: Colors.cyanAccent, size: 60), Text("Trk", style: TextStyle(color: Colors.cyanAccent.withOpacity(0.5)))]),
          ),
          Positioned(
            top: 60, left: 24, right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(16), border: Border.all(color: phaseColor, width: 2)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [const Text("AI 即時判定", style: TextStyle(color: Colors.grey, fontSize: 12)), Text(currentPhase, style: TextStyle(color: phaseColor, fontSize: 20, fontWeight: FontWeight.bold))],
                  ),
                  Text("${timeSeconds.toStringAsFixed(1)}s", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 40, left: 24, right: 24,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () { _timer?.cancel(); _navigateToResult(); },
              icon: const Icon(Icons.stop), label: const Text("中斷並結算"),
            ),
          ),
        ],
      ),
    );
  }
}