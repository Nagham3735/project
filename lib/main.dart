import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

// استيراد الملفات الخاصة بنا
import 'providers/mood_provider.dart';
import 'providers/theme_provider.dart'; // المزود الجديد الذي أنشأناه
import 'widgets/mood_card.dart';
import 'widgets/empty_state.dart';
import 'widgets/filter_widget.dart';
import 'screens/add_mood_screen.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyAzeBcdbhiepYpbiGNIIj0UOFapPce8CoI",
      authDomain: "moodtracker-64cb6.firebaseapp.com",
      projectId: "moodtracker-64cb6",
      storageBucket: "moodtracker-64cb6.firebasestorage.app",
      messagingSenderId: "229145518062",
      appId: "1:229145518062:web:9cd8f2a75d345395b3f8ff",
      measurementId: "G-XDTN4THTPF",
    ),
  );

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // هنا نستمع لتغير الثيم من المزود
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mood Tracker',
      // التصميم الفاتح
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        textTheme: GoogleFonts.latoTextTheme(),
      ),
      // التصميم الداكن
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal, 
          brightness: Brightness.dark
        ),
        textTheme: GoogleFonts.latoTextTheme(ThemeData.dark().textTheme),
      ),
      // ربط وضع التطبيق بالمزود
      themeMode: themeMode, 
      home: StreamBuilder(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
             return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          return const LoginScreen();
        },
      ),
    );
  }
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? selectedFilter;

  @override
  Widget build(BuildContext context) {
    final allEntries = ref.watch(moodProvider);
    final themeMode = ref.watch(themeProvider); // لمعرفة الحالة الحالية لتغيير شكل الأيقونة

    final filteredEntries = selectedFilter == null
        ? allEntries
        : allEntries.where((mood) => mood.mood == selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Tracker'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
          ),
          onPressed: () {
            // هنا يتم تغيير الثيم عند الضغط
            ref.read(themeProvider.notifier).toggleTheme();
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          FilterWidget(
            selectedFilter: selectedFilter,
            onSelected: (val) {
              setState(() {
                selectedFilter = val;
              });
            },
          ),
          Expanded(
            child: filteredEntries.isEmpty
                ? const EmptyState(message: 'No moods found matching your filter.')
                : ListView.builder(
                    itemCount: filteredEntries.length,
                    itemBuilder: (context, index) {
                      final mood = filteredEntries[index];
                      return Dismissible(
                        key: Key(mood.id),
                        background: Container(color: Colors.red),
                        onDismissed: (_) {
                          ref.read(moodProvider.notifier).deleteMood(mood.id);
                        },
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AddMoodScreen(moodToEdit: mood),
                              ),
                            );
                          },
                          child: MoodCard(entry: mood),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddMoodScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}