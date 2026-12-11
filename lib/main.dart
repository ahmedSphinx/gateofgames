import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gateofgames/global/app_data.dart';
import 'package:gateofgames/global/constants.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:gateofgames/global/app_colors.dart';
import 'package:gateofgames/global/theme_controller.dart';
import 'package:gateofgames/screens/splash_screen.dart';
import 'package:gateofgames/screens/user_screens/no_internet_screen.dart';
import 'firebase_options.dart';

/* flutter build apk --release  
flutter clean
flutter build appbundle --release
flutter run --release --no-sound-null-safety 
  */

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  //  await MobileAds.instance.initialize();

  MobileAds.instance.updateRequestConfiguration(RequestConfiguration(testDeviceIds: ['36662658E8101D5B96AF0552E385969A']));
  // Initialize Firebase Messaging
  await _initPushNotifications();
  runApp(
    MultiBlocProvider(
      providers: [BlocProvider(create: (_) => ThemeCubit()..loadTheme())],
      child: ResponsiveSizer(builder: (context, orientation, screenType) => MyApp()),
    ),
  );
}

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

Future<void> _initPushNotifications() async {
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  // Initialize flutter_local_notifications
  const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
  final InitializationSettings initializationSettings = InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
    Constarcts.myLoggingF('Receiveddf${UserData.data!['phone']!.toString()} a foreground message: [32m${message.notification?.title}[0m');
    FirebaseFirestore.instance.collection('usersNotifications').add({
      'title': message.notification?.title,
      'body': message.notification?.body,
      'data': message.data,
      'userId': UserData.data!['phone']!.toString(),
      'userName': UserData.data!['name']!.toString(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;
    if (notification != null && android != null) {
      await flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'default_channel',
            'Default',
            channelDescription: 'Default channel for notifications',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            // You can add more customization here
          ),
        ),
        payload: message.data['payload'],
      );
    }
  });

  // Handle background messages
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  Constarcts.myLoggingF('Receiveddf${UserData.data!['phone']!.toString()} a foreground message: [32m${message.notification?.title}[0m');
  FirebaseFirestore.instance.collection('usersNotifications').add({
    'title': message.notification?.title,
    'body': message.notification?.body,
    'data': message.data,
    'userId': UserData.data!['phone']!.toString(),
    'userName': UserData.data!['name']!.toString(),

    'createdAt': FieldValue.serverTimestamp(),
  });
  RemoteNotification? notification = message.notification;
  AndroidNotification? android = message.notification?.android;
  if (notification != null && android != null) {
    await flutterLocalNotificationsPlugin.show(
      notification.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'default_channel',
          'Default',
          channelDescription: 'Default channel for notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          // You can add more customization here
        ),
      ),
      payload: message.data['payload'],
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ValueNotifier<bool> _isOffline = ValueNotifier(false);
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  void _retryConnectivity() async {
    final Connectivity connectivity = Connectivity();
    final result = await connectivity.checkConnectivity();
    _isOffline.value = result.every((r) => r == ConnectivityResult.none);
  }

  @override
  void initState() {
    super.initState();
    final Connectivity connectivity = Connectivity();
    // Initial check
    connectivity.checkConnectivity().then((result) {
      _isOffline.value = result.every((r) => r == ConnectivityResult.none);
    });
    // Listen for changes
    _connectivitySubscription = connectivity.onConnectivityChanged.listen((result) {
      _isOffline.value = result.every((r) => r == ConnectivityResult.none);
    });
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    _isOffline.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.light(
              onSurfaceVariant: Colors.white,
              primary: AppColors.primary,
              onPrimary: Colors.black,
              secondary: AppColors.secColor,
              surface: const Color.fromARGB(255, 239, 239, 239),
              onSurface: const Color.fromARGB(255, 48, 44, 44),
              background: const Color.fromARGB(255, 240, 239, 239),
              error: AppColors.red,
              brightness: Brightness.light,
            ),
            brightness: Brightness.light,
            primaryColor: AppColors.primary,
            fontFamily: 'JannaR',
            scaffoldBackgroundColor: Colors.white,
            visualDensity: VisualDensity.adaptivePlatformDensity,
            appBarTheme: AppBarTheme(
              elevation: 0,
              backgroundColor: Colors.transparent,
              centerTitle: true,
              iconTheme: IconThemeData(color: AppColors.boldBlack, size: 22.sp),
              titleTextStyle: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20.sp, color: AppColors.boldBlack),
              toolbarHeight: 8.h,
            ),
            checkboxTheme: CheckboxThemeData(
              fillColor: MaterialStateProperty.resolveWith<Color>((states) {
                if (states.contains(MaterialState.selected)) {
                  return AppColors.boldBlack;
                }
                return AppColors.grey(themeMode) ?? Colors.black54;
              }),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            cardTheme: CardThemeData(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 4,
              color: Colors.white,
              margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
              shadowColor: AppColors.secColor.withOpacity(0.08),
            ),
            textTheme: TextTheme(
              bodyLarge: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 18.sp),
              bodyMedium: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 16.sp),
              bodySmall: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 14.sp),
              displayLarge: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 22.sp),
              displayMedium: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 20.sp),
              displaySmall: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 18.sp),
              headlineLarge: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 22.sp, fontWeight: FontWeight.bold),
              headlineMedium: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 20.sp, fontWeight: FontWeight.bold),
              headlineSmall: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 18.sp, fontWeight: FontWeight.bold),
              titleLarge: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 20.sp, fontWeight: FontWeight.bold),
              titleMedium: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 18.sp, fontWeight: FontWeight.bold),
              titleSmall: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 16.sp, fontWeight: FontWeight.bold),
              labelLarge: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 16.sp),
              labelMedium: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 14.sp),
              labelSmall: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 12.sp),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.primary, width: 1.2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.primary, width: 1.2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.secColor, width: 1.5),
              ),
              hintStyle: TextStyle(fontFamily: 'JannaR', color: AppColors.grey(themeMode), fontSize: 15.sp),
              labelStyle: TextStyle(fontFamily: 'JannaR', color: AppColors.boldBlack, fontSize: 16.sp),
            ),
            floatingActionButtonTheme: FloatingActionButtonThemeData(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 6,
            ),

            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                textStyle: TextStyle(color: Colors.white, fontFamily: 'JannaR'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                elevation: 4,
              ),
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: Colors.white,
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.grey(themeMode),
              selectedLabelStyle: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 15.sp),
              unselectedLabelStyle: TextStyle(fontFamily: 'JannaR', fontSize: 13.sp),
              type: BottomNavigationBarType.fixed,
              elevation: 8,
            ),
            dividerTheme: DividerThemeData(color: (AppColors.grey(themeMode) ?? Colors.grey).withOpacity(0.3), thickness: 1, space: 1.5.h),
            iconTheme: IconThemeData(color: AppColors.boldBlack, size: 22.sp),
            progressIndicatorTheme: ProgressIndicatorThemeData(color: AppColors.primary, linearTrackColor: (AppColors.grey(themeMode) ?? Colors.grey).withOpacity(0.2)),
            snackBarTheme: SnackBarThemeData(
              backgroundColor: AppColors.primary,
              contentTextStyle: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 16.sp),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              behavior: SnackBarBehavior.floating,
              elevation: 6,
            ),
            radioTheme: RadioThemeData(
              fillColor: MaterialStateProperty.resolveWith<Color>((states) {
                if (states.contains(MaterialState.selected)) {
                  return AppColors.boldBlack;
                }
                return AppColors.grey(themeMode) ?? Colors.grey;
              }),
            ),
            switchTheme: SwitchThemeData(
              overlayColor: MaterialStateProperty.resolveWith<Color>((states) {
                if (states.contains(MaterialState.selected)) {
                  return AppColors.primary.withOpacity(0.5);
                }
                return AppColors.grey(themeMode) ?? Colors.grey;
              }),

              thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
                if (states.contains(MaterialState.selected)) {
                  return themeMode == ThemeMode.dark ? Colors.white : AppColors.boldBlack;
                }
                return themeMode == ThemeMode.dark ? Colors.grey[700]! : Colors.grey[400]!;
              }),
              trackColor: MaterialStateProperty.resolveWith<Color>((states) {
                if (states.contains(MaterialState.selected)) {
                  return AppColors.primary;
                }
                return themeMode == ThemeMode.dark ? Colors.grey[700]! : Colors.grey[400]!;
              }),
            ),
            expansionTileTheme: ExpansionTileThemeData(
              iconColor: AppColors.boldBlack,
              collapsedIconColor: AppColors.boldBlack,
              textColor: AppColors.boldBlack,
              collapsedTextColor: AppColors.boldBlack,
              backgroundColor: Colors.white,
              collapsedBackgroundColor: Colors.white,
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primaryColor: AppColors.primary,
            colorScheme: ColorScheme.dark(
              onSurfaceVariant: Colors.white,
              primary: AppColors.primary,
              secondary: AppColors.secColor,
              surface: const Color(0xFF232323),
              onSurface: Colors.white,
              onPrimary: Colors.white,
              background: AppColors.boldBlackMOre,
              error: AppColors.red,
            ),
            fontFamily: 'JannaR',
            scaffoldBackgroundColor: const Color(0xFF181818),
            appBarTheme: AppBarTheme(
              elevation: 0,
              backgroundColor: Colors.transparent,
              centerTitle: true,
              iconTheme: IconThemeData(
                color: Colors.white, // light icons for dark theme
                size: 22.sp,
              ),
              titleTextStyle: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 20.sp, color: Colors.white),
              toolbarHeight: 8.h,
            ),
            cardTheme: CardThemeData(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              elevation: 4,
              color: const Color(0xFF232323),
              margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                textStyle: TextStyle(color: Colors.white, fontFamily: 'JannaR'),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                elevation: 4,
              ),
            ),
            textTheme: TextTheme(
              bodyLarge: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 18.sp),
              bodyMedium: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 16.sp),
              bodySmall: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 14.sp),
              displayLarge: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 22.sp),
              displayMedium: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 20.sp),
              displaySmall: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 18.sp),
              headlineLarge: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 22.sp, fontWeight: FontWeight.bold),
              headlineMedium: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold),
              headlineSmall: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold),
              titleLarge: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 20.sp, fontWeight: FontWeight.bold),
              titleMedium: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold),
              titleSmall: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.bold),
              labelLarge: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 16.sp),
              labelMedium: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 14.sp),
              labelSmall: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 12.sp),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF232323),
              contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.primary, width: 1.2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.primary, width: 1.2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.secColor, width: 1.5),
              ),
              hintStyle: TextStyle(fontFamily: 'JannaR', color: Colors.grey[400], fontSize: 15.sp),
              labelStyle: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 16.sp),
            ),
            floatingActionButtonTheme: FloatingActionButtonThemeData(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: const Color(0xFF232323),
              selectedItemColor: AppColors.primary,
              unselectedItemColor: Colors.grey[400],
              selectedLabelStyle: TextStyle(fontFamily: 'JannaR', fontWeight: FontWeight.bold, fontSize: 15.sp),
              unselectedLabelStyle: TextStyle(fontFamily: 'JannaR', fontSize: 13.sp),
              type: BottomNavigationBarType.fixed,
              elevation: 8,
            ),
            dividerTheme: DividerThemeData(color: Colors.grey[700]?.withOpacity(0.3), thickness: 1, space: 1.5.h),
            iconTheme: IconThemeData(color: Colors.white, size: 22.sp),
            progressIndicatorTheme: ProgressIndicatorThemeData(color: AppColors.primary, linearTrackColor: Colors.grey[700]?.withOpacity(0.2)),
            snackBarTheme: SnackBarThemeData(
              backgroundColor: AppColors.primary,
              contentTextStyle: TextStyle(fontFamily: 'JannaR', color: Colors.white, fontSize: 16.sp),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              behavior: SnackBarBehavior.floating,
              elevation: 6,
            ),
            radioTheme: RadioThemeData(
              fillColor: MaterialStateProperty.resolveWith<Color>((states) {
                if (states.contains(MaterialState.selected)) {
                  return Colors.white; // light icon for dark theme
                }
                return Colors.grey[400]!;
              }),
            ),
            switchTheme: SwitchThemeData(
              thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
                if (states.contains(MaterialState.selected)) {
                  return Colors.white; // light icon for dark theme
                }
                return Colors.grey[400]!;
              }),
              trackColor: MaterialStateProperty.resolveWith<Color>((states) {
                if (states.contains(MaterialState.selected)) {
                  return AppColors.primary;
                }
                return Colors.grey[700]!;
              }),
            ),
            expansionTileTheme: ExpansionTileThemeData(
              iconColor: Colors.white, // light icon for dark theme
              collapsedIconColor: Colors.white,
              textColor: Colors.white,
              collapsedTextColor: Colors.white,
              backgroundColor: const Color(0xFF232323),
              collapsedBackgroundColor: const Color(0xFF232323),
            ),
          ),
          themeMode: themeMode,
          title: 'G.O.G',
          home: SplashScreen(),
          builder: (context, child) {
            return ValueListenableBuilder<bool>(
              valueListenable: _isOffline,
              builder: (context, isOffline, _) {
                if (isOffline) {
                  return NoInternetScreen(onRetry: _retryConnectivity);
                }
                return Directionality(textDirection: TextDirection.rtl, child: child!);
              },
            );
          },
        );
      },
    );
  }
}
/*
class MyAppText extends StatefulWidget {
  const MyAppText({super.key});

  @override
  State<MyAppText> createState() => _MyAppTextState();
}

class _MyAppTextState extends State<MyAppText> {
  Future<void> getToken() async {
    final url = Uri.parse('https://accept.paymob.com/api/auth/tokens');
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({
      'api_key':
          'XlKMGVYQWlPaUpLVjFRaUxDSmhiR2NpT2lKSVV6VXhNaUo5LmV5SnVZVzFsSWpvaWFXNXBkR2xoYkNJc0ltTnNZWE56SWpvaVRXVnlZMmhoYm5RaUxDSndjbTltYVd4bFgzQnJJam95TVRReU5qWjkuQnRkRVZQZ2taWVhFM2w4b3kwNW1zRkF6N1ZYVFl4ZVpJT3FHSUJsTG9vYjh1XzlPWmRNQXZvdnpaUEMxZEoxcGVobTFxRXBjLVlCVDNBOVNyak96X0E=',
    });

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      //    Constarcts.myLoggingF('Token: $token');
    } else {
      //    Constarcts.myLoggingF('Failed to get token: ${response.statusCode} - ${response.body}');
    }
    Constarcts.myLoggingINS(jsonDecode(response.body));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Material App Bar')),
      body: Center(
        child: Column(
          children: [
            Text('Hello World'),
            TextButton(onPressed: getToken, child: const Text('Get Token')),

            SizedBox(height: 20),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                //   PaymobService.startPayment(1, '+201000000000');
              },
              child: Text('ادفع الآن'),
            ),
            SizedBox(height: 20),
            SizedBox(height: 20),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                FlutterPaymob.instance.payWithCard(
                  context: context,
                  currency: "EGP",
                  amount: 100,
                  onPayment: (response) {
                    response.success == true ? ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response.message ?? "Successes"))) : null;
                    Constarcts.myLoggingINS(response);
                  },
                );
              },
              child: const Text("Pay with card"),
            ),
            ElevatedButton(
              onPressed: () {
                FlutterPaymob.instance.payWithWallet(
                  context: context,
                  currency: "EGP",
                  amount: 100,
                  number: "01010101010",
                  onPayment: (response) {
                    Constarcts.myLoggingINS(response);
                    response.success == true ? ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response.message ?? "Successes"))) : null;
                  },
                );
              },
              child: const Text("Pay With Wallet"),
            ),
          ],
        ),
      ),
    );
  }
} 

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<ConnectivityResult> _connectionStatus = [ConnectivityResult.none];
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    initConnectivity();

    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(_updateConnectionStatus);
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initConnectivity() async {
    late List<ConnectivityResult> result;
    // Platform messages may fail, so we use a try/catch PlatformException.
    try {
      result = await _connectivity.checkConnectivity();
    } on PlatformException catch (e) {
      developer.log('Couldn\'t check connectivity status', error: e);
      return;
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) {
      return Future.value(null);
    }

    return _updateConnectionStatus(result);
  }

  Future<void> _updateConnectionStatus(List<ConnectivityResult> result) async {
    setState(() {
      _connectionStatus = result;
    });
    // ignore: avoid_print
      Constarcts.myLoggingF('Connectivity changed: $_connectionStatus');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connectivity Plus Example'), elevation: 4),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Spacer(flex: 2),
          Text('Active connection types:$_connectionStatus', style: Theme.of(context).textTheme.headlineMedium),
          const Spacer(),
          ListView(
            shrinkWrap: true,
            children: List.generate(_connectionStatus.length, (index) => Center(child: Text(_connectionStatus[index].toString(), style: Theme.of(context).textTheme.headlineSmall))),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}
 */