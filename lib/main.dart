import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'culture_api.dart';

// ==========================================
// DESIGN SYSTEM
// ==========================================

const paper = Color(0xFFF5F3EC);
const ink = Color(0xFF20211F);
const forest = Color(0xFF344C3D);
const sage = Color(0xFFC8D4B4);
const orange = Color(0xFFE46D43);
const muted = Color(0xFF777970);
const line = Color(0xFFD5D5CB);

const serif = 'Georgia';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ArtPickApp());
}

// ==========================================
// APP
// ==========================================

class ArtPickApp extends StatelessWidget {
  const ArtPickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ART PICK — Art is everywhere.',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(seedColor: forest, surface: paper),
        dividerColor: line,
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: ink),
          bodyLarge: TextStyle(color: ink),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 20,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(2),
            borderSide: const BorderSide(color: line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(2),
            borderSide: const BorderSide(color: line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(2),
            borderSide: const BorderSide(color: forest),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: forest,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator(color: forest)),
            );
          }

          return snapshot.hasData
              ? HomePage(key: ValueKey(snapshot.data!.uid))
              : const AuthPage();
        },
      ),
    );
  }
}

// ==========================================
// COMMON UI
// ==========================================

class BrandLogo extends StatelessWidget {
  final double size;

  const BrandLogo({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontFamily: serif,
          fontSize: size,
          fontWeight: FontWeight.bold,
          letterSpacing: -2.5,
          color: ink,
          height: 1,
        ),
        children: const [
          TextSpan(text: 'artpick'),
          TextSpan(
            text: '.',
            style: TextStyle(color: orange),
          ),
        ],
      ),
    );
  }
}

class EditorialLabel extends StatelessWidget {
  final String text;
  final Color color;

  const EditorialLabel(this.text, {super.key, this.color = muted});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 2,
        color: color,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onPressed;
  final String? buttonText;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.onPressed,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 70),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            children: [
              Icon(icon, size: 42, color: forest),
              const SizedBox(height: 22),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                description,
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted, height: 1.7),
              ),
              if (onPressed != null) ...[
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: onPressed,
                  child: Text(buttonText ?? '돌아가기'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// LOGIN & REGISTER
// ==========================================

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();

  bool isRegister = false;
  bool loading = false;
  bool hidePassword = true;
  String error = '';

  Future<void> submit() async {
    final enteredEmail = email.text.trim();
    final enteredPassword = password.text;
    final enteredName = name.text.trim();

    if (enteredEmail.isEmpty ||
        enteredPassword.isEmpty ||
        (isRegister && enteredName.isEmpty)) {
      setState(() => error = '모든 항목을 입력해주세요.');
      return;
    }

    if (enteredPassword.length < 6) {
      setState(() => error = '비밀번호는 6자 이상이어야 합니다.');
      return;
    }

    setState(() {
      loading = true;
      error = '';
    });

    try {
      if (isRegister) {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: enteredEmail,
              password: enteredPassword,
            );

        final user = credential.user!;

        await user.updateDisplayName(enteredName);

        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': enteredName,
          'email': enteredEmail,
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: enteredEmail,
          password: enteredPassword,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        switch (e.code) {
          case 'email-already-in-use':
            error = '이미 등록된 이메일입니다.';
            break;
          case 'weak-password':
            error = '비밀번호는 6자 이상이어야 합니다.';
            break;
          case 'invalid-email':
            error = '올바른 이메일 주소를 입력해주세요.';
            break;
          case 'invalid-credential':
          case 'wrong-password':
          case 'user-not-found':
            error = '이메일 또는 비밀번호가 올바르지 않습니다.';
            break;
          default:
            error = e.message ?? e.code;
        }
      });
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  Widget authForm() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const BrandLogo(size: 52),
          const SizedBox(height: 14),
          const EditorialLabel('YOUR PERSONAL CULTURE ARCHIVE'),
          const SizedBox(height: 50),
          Text(
            isRegister ? 'Join the club.' : 'Welcome back.',
            style: const TextStyle(
              fontFamily: serif,
              fontSize: 38,
              letterSpacing: -1.8,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isRegister ? '당신만의 문화 컬렉션을 시작해보세요.' : '오늘도 새로운 영감을 발견해보세요.',
            style: const TextStyle(color: muted),
          ),
          const SizedBox(height: 30),
          if (isRegister) ...[
            const EditorialLabel('01 / NAME'),
            const SizedBox(height: 8),
            TextField(
              controller: name,
              decoration: const InputDecoration(hintText: '이름'),
            ),
            const SizedBox(height: 18),
          ],
          const EditorialLabel('EMAIL ADDRESS'),
          const SizedBox(height: 8),
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(hintText: 'your@email.com'),
          ),
          const SizedBox(height: 18),
          const EditorialLabel('PASSWORD'),
          const SizedBox(height: 8),
          TextField(
            controller: password,
            obscureText: hidePassword,
            onSubmitted: (_) {
              if (!loading) submit();
            },
            decoration: InputDecoration(
              hintText: '비밀번호',
              suffixIcon: IconButton(
                onPressed: () => setState(() => hidePassword = !hidePassword),
                icon: Icon(
                  hidePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
              ),
            ),
          ),
          if (error.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              error,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: loading ? null : submit,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    loading
                        ? 'PLEASE WAIT...'
                        : isRegister
                        ? 'CREATE ACCOUNT'
                        : 'SIGN IN',
                    style: const TextStyle(
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: loading
                ? null
                : () => setState(() {
                    isRegister = !isRegister;
                    error = '';
                  }),
            child: Text(isRegister ? '이미 계정이 있나요? 로그인' : '처음 방문하셨나요? 회원가입'),
          ),
          const SizedBox(height: 35),
          const Divider(),
          const SizedBox(height: 10),
          const EditorialLabel('ART PICK © 2026 — MADE FOR THE CURIOUS.'),
        ],
      ),
    );
  }

  Widget authArtwork() {
    return Container(
      color: forest,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: ArtCoverPainter(
              seed: 24,
              background: forest,
              foreground: sage,
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xAA20211F)],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(44),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EditorialLabel(
                  'ART PICK / THE CULTURE EDIT',
                  color: Colors.white,
                ),
                Spacer(),
                Text(
                  'Art is\neverywhere.',
                  style: TextStyle(
                    fontFamily: serif,
                    fontSize: 66,
                    height: .98,
                    letterSpacing: -3,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 22),
                Text(
                  '일상 속 예술을 발견하다.',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                SizedBox(height: 20),
                EditorialLabel(
                  'DISCOVER. COLLECT. EXPERIENCE.',
                  color: Colors.white70,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;

    return Scaffold(
      body: wide
          ? Row(
              children: [
                Expanded(child: authArtwork()),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(40),
                      child: authForm(),
                    ),
                  ),
                ),
              ],
            )
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: authForm(),
              ),
            ),
    );
  }
}

// ==========================================
// HOME PAGE
// ==========================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final user = FirebaseAuth.instance.currentUser!;
  final searchController = TextEditingController();

  int tab = 0;
  int requestId = 0;

  String category = '14';
  String keyword = '';
  String error = '';

  bool loading = true;

  List<Map<String, dynamic>> events = [];

  CollectionReference<Map<String, dynamic>> get favorites => FirebaseFirestore
      .instance
      .collection('users')
      .doc(user.uid)
      .collection('favorites');

  @override
  void initState() {
    super.initState();
    loadEvents();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> loadEvents() async {
    final currentRequest = ++requestId;

    setState(() {
      loading = true;
      error = '';
      events = [];
    });

    try {
      final result = await CultureApi.fetchEvents(category);

      if (!mounted || currentRequest != requestId) return;

      setState(() => events = result);
    } catch (e) {
      if (!mounted || currentRequest != requestId) return;

      setState(() => error = '$e');
    } finally {
      if (mounted && currentRequest == requestId) {
        setState(() => loading = false);
      }
    }
  }

  void changeCategory(String value) {
    if (category == value) return;

    setState(() => category = value);
    loadEvents();
  }

  Future<void> toggleFavorite(Map<String, dynamic> event, bool saved) async {
    final id = '${event['contentid'] ?? ''}';

    if (id.isEmpty) return;

    try {
      if (saved) {
        await favorites.doc(id).delete();
      } else {
        await favorites.doc(id).set(event);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: forest,
            content: Text(saved ? '컬렉션에서 삭제했습니다.' : '나만의 컬렉션에 추가했습니다.'),
            duration: const Duration(seconds: 2),
          ),
        );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('저장 오류: $e')));
    }
  }

  String eventType(Map<String, dynamic> event) {
    return '${event['contenttypeid']}' == '15' ? 'FESTIVAL' : 'CULTURE';
  }

  String eventAddress(Map<String, dynamic> event) {
    final address = '${event['addr1'] ?? ''}'.trim();

    return address.isEmpty ? '주소 정보 없음' : address;
  }

  // ========================================
  // DETAIL DIALOG
  // ========================================

  void showDetail(Map<String, dynamic> event, bool saved) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: paper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EventImage(event: event, height: 270),
                Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          EditorialLabel(
                            'ART PICK / ${eventType(event)}',
                            color: forest,
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${event['title'] ?? '문화공간'}',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 22),
                      const Divider(),
                      const SizedBox(height: 18),
                      const EditorialLabel('01 / LOCATION'),
                      const SizedBox(height: 8),
                      Text(eventAddress(event)),
                      const SizedBox(height: 24),
                      const EditorialLabel('02 / CONTACT'),
                      const SizedBox(height: 8),
                      Text(
                        '${event['tel'] ?? ''}'.trim().isEmpty
                            ? '등록된 전화번호가 없습니다.'
                            : '${event['tel']}',
                      ),
                      const SizedBox(height: 24),
                      const EditorialLabel('03 / SOURCE'),
                      const SizedBox(height: 8),
                      const Text('한국관광공사 TourAPI'),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(dialogContext);
                            toggleFavorite(event, saved);
                          },
                          icon: Icon(
                            saved ? Icons.favorite : Icons.favorite_border,
                          ),
                          label: Text(saved ? '컬렉션에서 삭제' : '나의 컬렉션에 추가'),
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
    );
  }

  // ========================================
  // EDITORIAL HEADER
  // ========================================

  Widget navigationItem(String label, int index) {
    final selected = tab == index;

    return InkWell(
      onTap: () => setState(() => tab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? orange : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            letterSpacing: 1.5,
            fontWeight: FontWeight.bold,
            color: selected ? ink : muted,
          ),
        ),
      ),
    );
  }

  Widget header(bool wide) {
    return Container(
      color: paper,
      padding: EdgeInsets.symmetric(horizontal: wide ? 40 : 20, vertical: 14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1320),
          child: Row(
            children: [
              InkWell(
                onTap: () => setState(() => tab = 0),
                child: const BrandLogo(),
              ),
              if (wide) ...[
                const SizedBox(width: 18),
                const EditorialLabel('THE CULTURE EDIT'),
              ],
              const Spacer(),
              if (wide) ...[
                navigationItem('EXPLORE', 0),
                navigationItem('COLLECTION', 1),
                navigationItem('MY PAGE', 2),
              ],
              const SizedBox(width: 8),
              IconButton(
                tooltip: '로그아웃',
                onPressed: () => FirebaseAuth.instance.signOut(),
                icon: const Icon(Icons.logout, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ========================================
  // HERO SECTION
  // ========================================

  Widget heroSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;

        final headline = Padding(
          padding: EdgeInsets.symmetric(vertical: wide ? 24 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.circle, size: 9, color: orange),
                  SizedBox(width: 8),
                  EditorialLabel(
                    'VOL. 01 — DISCOVER YOUR TASTE',
                    color: forest,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Art is',
                style: TextStyle(
                  fontFamily: serif,
                  fontSize: wide ? 88 : 55,
                  height: .95,
                  letterSpacing: -4,
                  color: ink,
                ),
              ),
              Text(
                'everywhere.',
                style: TextStyle(
                  fontFamily: serif,
                  fontStyle: FontStyle.italic,
                  fontSize: wide ? 88 : 52,
                  height: 1.05,
                  letterSpacing: -4,
                  color: forest,
                ),
              ),
              const SizedBox(height: 24),
              Container(width: 65, height: 3, color: orange),
              const SizedBox(height: 24),
              const Text(
                '일상 속 예술을 발견하다.',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '전국의 문화시설과 축제를 탐색하고,\n'
                '당신만의 문화적 취향을 수집해보세요.',
                style: TextStyle(color: muted, height: 1.8, fontSize: 14),
              ),
            ],
          ),
        );

        final artwork = SizedBox(
          height: wide ? 340 : 210,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: ArtCoverPainter(
                  seed: 45,
                  background: sage,
                  foreground: forest,
                ),
              ),
              const Positioned(
                top: 16,
                left: 16,
                child: EditorialLabel('FIG. 01 / ART IN LIFE', color: forest),
              ),
              Positioned(
                bottom: 16,
                right: 16,
                child: Container(
                  color: paper,
                  padding: const EdgeInsets.all(10),
                  child: const Icon(Icons.north_east, color: forest, size: 25),
                ),
              ),
            ],
          ),
        );

        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(flex: 6, child: headline),
              const SizedBox(width: 36),
              Expanded(flex: 4, child: artwork),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [headline, const SizedBox(height: 12), artwork],
        );
      },
    );
  }

  // ========================================
  // SEARCH & FILTER
  // ========================================

  Widget categoryButton(String label, String value, IconData icon) {
    final selected = category == value;

    return InkWell(
      onTap: () => changeCategory(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? forest : Colors.transparent,
          border: Border.all(color: selected ? forest : line),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: selected ? Colors.white : forest),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: selected ? Colors.white : forest,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget searchSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const EditorialLabel('FIND YOUR NEXT INSPIRATION'),
        const SizedBox(height: 12),
        TextField(
          controller: searchController,
          onChanged: (value) => setState(() => keyword = value),
          decoration: InputDecoration(
            hintText: '어떤 문화공간을 찾고 있나요?',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: keyword.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      searchController.clear();
                      setState(() => keyword = '');
                    },
                    icon: const Icon(Icons.close),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            categoryButton('문화시설', '14', Icons.museum_outlined),
            categoryButton('축제 및 행사', '15', Icons.celebration_outlined),
            IconButton(
              tooltip: '데이터 새로고침',
              onPressed: loadEvents,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ],
    );
  }

  // ========================================
  // GALLERY CARD
  // ========================================

  Widget eventCard(Map<String, dynamic> event, bool saved, int index) {
    return InkWell(
      onTap: () => showDetail(event, saved),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              EventImage(event: event, height: 205),
              Positioned(
                top: 12,
                right: 12,
                child: Material(
                  color: paper,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: saved ? '컬렉션에서 삭제' : '컬렉션에 추가',
                    onPressed: () => toggleFavorite(event, saved),
                    icon: Icon(
                      saved ? Icons.favorite : Icons.favorite_border,
                      color: saved ? orange : forest,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              EditorialLabel(
                '${(index + 1).toString().padLeft(2, '0')}'
                ' / ${eventType(event)}',
                color: forest,
              ),
              const Spacer(),
              const Icon(Icons.north_east, size: 17, color: forest),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${event['title'] ?? '문화공간'}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -.7,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            eventAddress(event),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: muted, fontSize: 12, height: 1.5),
          ),
          const Spacer(),
          const Divider(),
        ],
      ),
    );
  }

  Widget eventGrid(List<Map<String, dynamic>> list, Set<String> savedIds) {
    if (list.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off,
        title: '표시할 장소가 없습니다.',
        description: '다른 검색어나 카테고리를 선택해보세요.',
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        final columns = width >= 1100
            ? 4
            : width >= 760
            ? 3
            : width >= 480
            ? 2
            : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisExtent: 345,
            crossAxisSpacing: 24,
            mainAxisSpacing: 24,
          ),
          itemCount: list.length,
          itemBuilder: (context, index) {
            final event = list[index];

            return eventCard(
              event,
              savedIds.contains('${event['contentid']}'),
              index,
            );
          },
        );
      },
    );
  }

  Widget sectionHeading(String number, String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: ink),
        const SizedBox(height: 18),
        EditorialLabel(number, color: forest),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(
            fontFamily: serif,
            fontSize: 40,
            letterSpacing: -1.8,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 10),
        Text(description, style: const TextStyle(color: muted, fontSize: 13)),
        const SizedBox(height: 26),
      ],
    );
  }

  // ========================================
  // EXPLORE PAGE
  // ========================================

  Widget explore(Set<String> savedIds) {
    final query = keyword.toLowerCase().trim();

    final filtered = events.where((event) {
      final title = '${event['title'] ?? ''}'.toLowerCase();
      final address = '${event['addr1'] ?? ''}'.toLowerCase();

      return title.contains(query) || address.contains(query);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heroSection(),
        const SizedBox(height: 40),
        searchSection(),
        const SizedBox(height: 42),
        sectionHeading(
          '01 / EXPLORE',
          'Discover places.',
          '당신의 다음 문화생활을 위한 공간들',
        ),
        Row(
          children: [
            Text(
              category == '14' ? '문화시설' : '축제 및 행사',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            EditorialLabel('${filtered.length} PLACES FOUND', color: forest),
          ],
        ),
        const SizedBox(height: 20),
        if (loading)
          const Padding(
            padding: EdgeInsets.all(70),
            child: Center(child: CircularProgressIndicator(color: forest)),
          )
        else if (error.isNotEmpty)
          EmptyState(
            icon: Icons.cloud_off_outlined,
            title: '데이터를 불러오지 못했습니다.',
            description: error,
            onPressed: loadEvents,
            buttonText: '다시 시도',
          )
        else
          eventGrid(filtered, savedIds),
      ],
    );
  }

  // ========================================
  // COLLECTION PAGE
  // ========================================

  Widget collectionPage(
    List<Map<String, dynamic>> savedEvents,
    Set<String> savedIds,
    bool waiting,
    String? firestoreError,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        sectionHeading(
          '02 / PERSONAL ARCHIVE',
          'My collection.',
          '당신이 발견한 문화적 취향을 모아둔 공간',
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          color: sage,
          child: Row(
            children: [
              const Icon(Icons.favorite_border, color: forest, size: 42),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${savedEvents.length}',
                      style: const TextStyle(
                        fontFamily: serif,
                        fontSize: 52,
                        height: 1,
                        color: forest,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const EditorialLabel('COLLECTED PLACES', color: forest),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        if (firestoreError != null)
          EmptyState(
            icon: Icons.error_outline,
            title: '컬렉션을 불러올 수 없습니다.',
            description: firestoreError,
          )
        else if (waiting)
          const Center(child: CircularProgressIndicator(color: forest))
        else if (savedEvents.isEmpty)
          EmptyState(
            icon: Icons.favorite_border,
            title: '아직 비어 있는 컬렉션',
            description:
                '마음에 드는 문화공간의 하트 버튼을 눌러\n'
                '나만의 문화 컬렉션을 완성해보세요.',
            onPressed: () => setState(() => tab = 0),
            buttonText: '문화공간 탐색하기',
          )
        else
          eventGrid(savedEvents, savedIds),
      ],
    );
  }

  // ========================================
  // PROFILE PAGE
  // ========================================

  Widget profile(int count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 30),
        sectionHeading(
          '03 / THE COLLECTOR',
          'My archive.',
          '나의 문화생활과 취향을 기록하는 공간',
        ),
        StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            final name =
                '${snapshot.data?.data()?['name'] ?? user.displayName ?? '사용자'}';

            return Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: forest,
                border: Border.all(color: forest),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const EditorialLabel(
                    'ART PICK / MEMBERSHIP',
                    color: Colors.white70,
                  ),
                  const SizedBox(height: 30),
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: sage,
                    child: Text(
                      name.isEmpty ? 'A' : name[0],
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: forest,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '$name님, 환영합니다.',
                    style: const TextStyle(
                      fontSize: 27,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    user.email ?? '',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 30),
                  const Divider(color: Colors.white30),
                  const SizedBox(height: 20),
                  const EditorialLabel(
                    'THE CURIOUS CLUB — EST. 2026',
                    color: Colors.white70,
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(border: Border.all(color: line)),
          child: Row(
            children: [
              const Icon(
                Icons.collections_bookmark_outlined,
                color: forest,
                size: 30,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const EditorialLabel('MY COLLECTION'),
                    const SizedBox(height: 8),
                    Text(
                      '저장한 문화공간 $count개',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => tab = 1),
                icon: const Icon(Icons.arrow_forward),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        OutlinedButton.icon(
          onPressed: () => FirebaseAuth.instance.signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('로그아웃'),
        ),
      ],
    );
  }

  // ========================================
  // FOOTER
  // ========================================

  Widget footer() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 65),
        Divider(color: ink),
        SizedBox(height: 24),
        BrandLogo(size: 30),
        SizedBox(height: 14),
        Text(
          'Discover. Collect. Experience.',
          style: TextStyle(
            fontFamily: serif,
            fontStyle: FontStyle.italic,
            fontSize: 18,
            color: forest,
          ),
        ),
        SizedBox(height: 18),
        Text(
          '데이터 출처: 한국관광공사 국문 관광정보 서비스\n'
          'TourAPI · Firebase · Flutter Web',
          style: TextStyle(color: muted, fontSize: 11, height: 1.8),
        ),
        SizedBox(height: 12),
        EditorialLabel('© 2026 ART PICK'),
        SizedBox(height: 24),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: favorites.snapshots(),
      builder: (context, snapshot) {
        final savedEvents =
            snapshot.data?.docs.map((doc) => doc.data()).toList() ??
            <Map<String, dynamic>>[];

        final savedIds = savedEvents
            .map((event) => '${event['contentid']}')
            .toSet();

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                header(wide),
                const Divider(height: 1, color: ink),
                Expanded(
                  child: SingleChildScrollView(
                    key: ValueKey(tab),
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? 40 : 20,
                      vertical: 28,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1320),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (tab == 0)
                              explore(savedIds)
                            else if (tab == 1)
                              collectionPage(
                                savedEvents,
                                savedIds,
                                snapshot.connectionState ==
                                    ConnectionState.waiting,
                                snapshot.hasError ? '${snapshot.error}' : null,
                              )
                            else
                              profile(savedEvents.length),
                            footer(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  backgroundColor: paper,
                  indicatorColor: sage,
                  selectedIndex: tab,
                  onDestinationSelected: (index) => setState(() => tab = index),
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore),
                      label: '탐색',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.favorite_border),
                      selectedIcon: Icon(Icons.favorite),
                      label: '컬렉션',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: '마이페이지',
                    ),
                  ],
                ),
        );
      },
    );
  }
}

// ==========================================
// EXTERNAL IMAGE & ARTWORK FALLBACK
// ==========================================

class EventImage extends StatelessWidget {
  final Map<String, dynamic> event;
  final double height;

  const EventImage({super.key, required this.event, required this.height});

  String normalizeUrl(dynamic value) {
    final url = '${value ?? ''}'.trim();

    if (url.startsWith('http://')) {
      return url.replaceFirst('http://', 'https://');
    }

    return url;
  }

  Widget fallback() {
    final title = '${event['title'] ?? 'ART PICK'}';
    final id = '${event['contentid'] ?? title}';

    final seed = id.codeUnits.fold<int>(
      0,
      (sum, value) => (sum * 31 + value) & 0x7fffffff,
    );

    final palettes = [
      [sage, forest],
      [const Color(0xFFE6C6A9), const Color(0xFF9C4D34)],
      [const Color(0xFFD5D9E8), const Color(0xFF525F83)],
      [const Color(0xFFE4D8C5), const Color(0xFF927451)],
      [const Color(0xFFDCCBD7), const Color(0xFF77566C)],
      [const Color(0xFFF0C65C), const Color(0xFF344C3D)],
      [const Color(0xFFB9D0D1), const Color(0xFF335C67)],
      [const Color(0xFFE8D9C6), const Color(0xFF20211F)],
    ];

    final colors = palettes[seed % palettes.length];

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: ArtCoverPainter(
              seed: seed,
              background: colors[0],
              foreground: colors[1],
            ),
          ),
          Positioned(
            bottom: 10,
            left: 10,
            child: Container(
              color: colors[0],
              padding: const EdgeInsets.all(7),
              child: Text(
                'ARTPICK / ARCHIVE\n'
                'GENERATED COVER · 대체 이미지',
                style: TextStyle(
                  color: colors[1],
                  fontSize: 8,
                  letterSpacing: .7,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget loadImage(List<String> urls, int index) {
    if (index >= urls.length) return fallback();

    return Image.network(
      urls[index],
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      errorBuilder: (context, error, stackTrace) {
        return loadImage(urls, index + 1);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final urls = [
      normalizeUrl(event['firstimage']),
      normalizeUrl(event['firstimage2']),
    ].where((url) => url.startsWith('https://')).toSet().toList();

    return ClipRect(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: urls.isEmpty ? fallback() : loadImage(urls, 0),
      ),
    );
  }
}

// ==========================================
// PROCEDURAL ART COVER
// ==========================================

class ArtCoverPainter extends CustomPainter {
  final int seed;
  final Color background;
  final Color foreground;

  ArtCoverPainter({
    required this.seed,
    required this.background,
    required this.foreground,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    final paint = Paint()..color = foreground;

    switch (seed % 6) {
      case 0:
        canvas.drawCircle(Offset(w * .68, h * .40), h * .55, paint);

        canvas.drawRect(
          Rect.fromLTWH(w * .12, h * .12, w * .30, h * .78),
          Paint()..color = paper,
        );

        canvas.drawCircle(
          Offset(w * .34, h * .60),
          h * .23,
          Paint()..color = orange,
        );
        break;

      case 1:
        for (int i = 0; i < 6; i++) {
          canvas.drawOval(
            Rect.fromLTWH(w * .02 + i * w * .16, h * .10, w * .32, h * .75),
            Paint()
              ..color = foreground
              ..style = PaintingStyle.stroke
              ..strokeWidth = h * .035,
          );
        }
        break;

      case 2:
        canvas.translate(w * .55, h * .45);
        canvas.rotate(.6);

        for (int i = 0; i < 9; i++) {
          canvas.drawRect(
            Rect.fromLTWH(-w * .7 + i * w * .17, -h, w * .08, h * 2),
            paint,
          );
        }
        break;

      case 3:
        for (int i = 0; i < 5; i++) {
          canvas.drawCircle(
            Offset(w * .5, h * .5),
            h * (.10 + i * .13),
            Paint()
              ..color = foreground
              ..style = PaintingStyle.stroke
              ..strokeWidth = h * .04,
          );
        }

        canvas.drawCircle(
          Offset(w * .5, h * .5),
          h * .1,
          Paint()..color = orange,
        );
        break;

      case 4:
        canvas.drawRect(Rect.fromLTWH(0, 0, w * .5, h * .5), paint);

        canvas.drawRect(Rect.fromLTWH(w * .5, h * .5, w * .5, h * .5), paint);

        canvas.drawCircle(
          Offset(w * .5, h * .5),
          h * .35,
          Paint()..color = paper,
        );

        canvas.drawCircle(
          Offset(w * .5, h * .5),
          h * .16,
          Paint()..color = orange,
        );
        break;

      default:
        for (int i = 0; i < 5; i++) {
          final path = Path()
            ..moveTo(w * .12 + i * w * .18, h)
            ..lineTo(w * .12 + i * w * .18, h * .45)
            ..quadraticBezierTo(
              w * .30 + i * w * .18,
              -h * .25,
              w * .48 + i * w * .18,
              h * .45,
            )
            ..lineTo(w * .48 + i * w * .18, h);

          canvas.drawPath(
            path,
            Paint()
              ..color = foreground
              ..style = PaintingStyle.stroke
              ..strokeWidth = h * .05,
          );
        }
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ArtCoverPainter oldDelegate) {
    return oldDelegate.seed != seed ||
        oldDelegate.background != background ||
        oldDelegate.foreground != foreground;
  }
}
