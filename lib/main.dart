
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

// User repository and ViewModel
import 'package:project_demo/repository/user_repo.dart';
import 'package:project_demo/repository/user_repo_impl.dart';
import 'package:project_demo/viewmodel/user_view_model.dart';

// Product repository and ViewModel
import 'package:project_demo/repository/product_repo.dart';
import 'package:project_demo/repository/product_repo_impl.dart';
import 'package:project_demo/viewmodel/product_view_model.dart';

// Image repository and ViewModel
import 'package:project_demo/repository/image_repo.dart';
import 'package:project_demo/repository/image_repo_impl.dart';
import 'package:project_demo/viewmodel/image_view_model.dart';

// Splash screen
import 'package:project_demo/view/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [

        // USER REPOSITORY
        Provider<UserRepo>(
          create: (_) => UserRepoImpl(),
        ),

        // USER VIEWMODEL
        ChangeNotifierProvider<UserViewModel>(
          create: (context) => UserViewModel(
            userRepo: context.read<UserRepo>(),
          ),
        ),

        // PRODUCT REPOSITORY
        Provider<ProductRepo>(
          create: (_) => ProductRepoImpl(),
        ),

        // PRODUCT VIEWMODEL
        ChangeNotifierProvider<ProductViewModel>(
          create: (context) => ProductViewModel(
            productRepo: context.read<ProductRepo>(),
          ),
        ),

        // IMAGE REPOSITORY
        Provider<ImageRepo>(
          create: (_) => ImageRepoImpl(),
        ),

        // IMAGE VIEWMODEL
        ChangeNotifierProvider<ImageViewModel>(
          create: (context) => ImageViewModel(
            imageRepo: context.read<ImageRepo>(),
          ),
        ),
      ],

      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',

        theme: ThemeData(
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
          ),
        ),

        home: const SplashScreen(),
      ),
    );
  }
}
