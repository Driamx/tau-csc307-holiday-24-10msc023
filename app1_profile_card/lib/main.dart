import 'package:material_ui/material_ui.dart';

const name = 'Bayode Samuel Victor';
const matricNo = '24/10MSC023';
const level = '300 Level';
const department = 'Mathematics and Computing Science';
const bio = 'I love building things with code and telling stories.';
const email = 'bayode.samuel@st.tau.edu.ng';
const phone = '08000000000';
const github = 'samuelvictor';

void main() => runApp(const ProfileApp());

class ProfileApp extends StatefulWidget {
  const ProfileApp({super.key});

  @override
  State<ProfileApp> createState() => _ProfileAppState();
}

class _ProfileAppState extends State<ProfileApp> {
  bool isDark = false;

  Widget contact(IconData icon, String title, String value) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }

  Widget idCard() {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 6,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [Colors.indigo, Colors.deepPurple]),
            ),
            child: Column(
              children: [
                const Text('TAU STUDENT ID',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2)),
                const SizedBox(height: 16),
                CircleAvatar(
                  radius: 74,
                  backgroundColor: Colors.white,
                  child: ClipOval(
                    child: Image.asset(
                      'assets/profile.jpg',
                      width: 140,
                      height: 140,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stack) => const Icon(
                          Icons.person,
                          size: 90,
                          color: Colors.indigo),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Text(name,
                    textAlign: TextAlign.center,
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const Text(department, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    Chip(label: Text(matricNo)),
                    Chip(label: Text(level)),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(bio, textAlign: TextAlign.center),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
          colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Student Digital ID'),
          actions: [
            Icon(isDark ? Icons.dark_mode : Icons.light_mode),
            Switch(
              value: isDark,
              onChanged: (value) => setState(() => isDark = value),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  idCard(),
                  const SizedBox(height: 12),
                  contact(Icons.email, 'Email', email),
                  contact(Icons.phone, 'Phone', phone),
                  contact(Icons.code, 'GitHub', github),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}