import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


import 'firebase_options.dart';

import 'models/menu_package.dart';
import 'screens/guest_home_page.dart';
import 'screens/package_detail_page.dart';
import 'screens/register_page.dart';
import 'screens/login_page.dart';
import 'screens/user_dashboard_page.dart';
import 'screens/booking_details_page.dart';
import 'screens/booking_summary_page.dart';
import 'screens/my_reservations_page.dart';
import 'screens/edit_booking_page.dart';

// Admin pages
import 'screens/admin_dashboard_page.dart';
import 'screens/admin_manage_packages_page.dart';
import 'screens/admin_manage_users_page.dart';
import 'screens/admin_manage_reservations_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const LuxuryRestaurantApp());
}

class LuxuryRestaurantApp extends StatelessWidget {
  const LuxuryRestaurantApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter(
      initialLocation: '/',
      routes: [

        // GUEST FLOW

        GoRoute(
          path: '/',
          name: 'guestHome',
          builder: (context, state) => const GuestHomePage(),
        ),
        GoRoute(
          path: '/package',
          name: 'packageDetail',
          builder: (context, state) {
            final pkg = state.extra as MenuPackage;
            return PackageDetailPage(package: pkg);
          },
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterPage(),
        ),
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginPage(),
        ),


        // USER FLOW

        GoRoute(
          path: '/userHome',
          name: 'userHome',
          builder: (context, state) => const UserDashboardPage(),
        ),
        GoRoute(
          path: '/bookingDetails',
          name: 'bookingDetails',
          builder: (context, state) {
            final pkg = state.extra as MenuPackage;
            return BookingDetailsPage(package: pkg);
          },
        ),
        GoRoute(
          path: '/bookingSummary',
          name: 'bookingSummary',
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            return BookingSummaryPage(
              package: data['package'] as MenuPackage,
              eventDate: data['eventDate'] as DateTime,
              eventTime: data['eventTime'] as TimeOfDay,
              guests: data['guests'] as int,
              total: data['total'] as double,
            );
          },
        ),
        GoRoute(
          path: '/myReservations',
          name: 'myReservations',
          builder: (context, state) => const MyReservationsPage(),
        ),
        GoRoute(
          path: '/editBooking',
          name: 'editBooking',
          builder: (context, state) {
            final reservation = state.extra as Map<String, dynamic>;
            return EditBookingPage(reservation: reservation);
          },
        ),


        // ADMIN FLOW

        GoRoute(
          path: '/adminDashboard',
          name: 'adminDashboard',
          builder: (context, state) => const AdminDashboardPage(),
        ),
        GoRoute(
          path: '/adminManagePackages',
          name: 'adminManagePackages',
          builder: (context, state) => const AdminManagePackagesPage(),
        ),
        GoRoute(
          path: '/adminManageUsers',
          name: 'adminManageUsers',
          builder: (context, state) => const AdminManageUsersPage(),
        ),
        GoRoute(
          path: '/adminManageReservations',
          name: 'adminManageReservations',
          builder: (context, state) => const AdminManageReservationsPage(),
        ),
      ],
    );

    return MaterialApp.router(
      routerConfig: router,
      title: 'Luxury Restaurant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4B3FFF)),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
    );
  }
}