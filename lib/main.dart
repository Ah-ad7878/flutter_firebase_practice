import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_firebase_practice/add_student.dart';
import 'package:flutter_firebase_practice/authentication_provider.dart';
import 'package:flutter_firebase_practice/firebase_options.dart';
import 'package:flutter_firebase_practice/login_page.dart';
import 'package:flutter_firebase_practice/provider.dart';
import 'package:flutter_firebase_practice/show_list.dart';
import 'package:flutter_firebase_practice/update_data.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ProviderClass()),
        ChangeNotifierProvider(create: (context) => AuthenticationProvider()),
      ],
      child: LoginPage(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: Size(393, 852),
      child: MaterialApp(
        title: 'Firebase_practice',
        debugShowCheckedModeBanner: false,
        initialRoute: '/',
        routes: {
          '/': (context) => AddStudent(),
          '/list': (context) => ShowList(),
          '/update': (context) => UpdateData(),
        },
      ),
    );
  }
}
