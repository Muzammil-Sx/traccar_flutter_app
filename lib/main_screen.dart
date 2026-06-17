// ignore_for_file: use_build_context_synchronously, unused_import

import 'dart:io';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart'; // FIXED: Location check karne ke liye naya package import kiya
import 'package:navis/main.dart';
import 'package:navis/password_service.dart';
import 'package:navis/preferences.dart';

import 'geolocation_service.dart';
import 'l10n/app_localizations.dart';
import 'settings_screen.dart';
import 'status_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  bool trackingEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshState();
    }
  }

  Future<void> _refreshState() async {
    final tracking = await GeolocationService.tracker.isTracking();
    if (!mounted) return;
    setState(() {
      trackingEnabled = tracking;
    });
  }

  // FIXED ACTION: Location status check karne aur switch ko alert box dene ka complete function
  Future<void> _handleTrackingToggle(bool value) async {
    if (value) {
      // 1. Check karein ke mobile phone ka apna hardware GPS Location service ON hai ya nahi?
      bool isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
      
      if (!isLocationServiceEnabled) {
        if (!mounted) return;
        
        // 2. Agar band hai to toggle button ON nahi hoga aur screen par warning alert khulega
        await showDialog(
          context: context,
          barrierDismissible: false, // User jab tak settings theek na kare popup nahi hatega
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.location_off, color: Colors.red),
                SizedBox(width: 10),
                Text("Location Disabled"),
              ],
            ),
            content: const Text(
              "Aapke mobile ki GPS Location band hai. Tracking shuru karne ke liye settings se location ON karna lazmi hai.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  // Direct mobile ki system location setting window open karega
                  await Geolocator.openLocationSettings();
                },
                child: const Text("Turn On Location"),
              ),
            ],
          ),
        );
        return; // Function ko yahan se terminate kar dega taake toggle shuru na ho
      }
    }

    // 3. Agar Location pehle se ON hai, to secure authentication check karega jaisa pehle tha
    if (await PasswordService.authenticate(context) && mounted) {
      if (value) {
        FirebaseCrashlytics.instance.log('tracking_toggle_start');
        await GeolocationService.tracker.start(Preferences.buildConfig());
        if (!mounted) return;
        setState(() => trackingEnabled = true);
      } else {
        FirebaseCrashlytics.instance.log('tracking_toggle_stop');
        await GeolocationService.tracker.stop();
        if (mounted) setState(() => trackingEnabled = false);
      }
    }
  }

  Widget _buildTrackingCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.trackingTitle),
              titleTextStyle: Theme.of(context).textTheme.headlineMedium,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.idLabel),
              subtitle: Text(Preferences.instance.getString(Preferences.id) ?? ''),
            ),
            if (Platform.isAndroid) ...[
              Text(
                AppLocalizations.of(context)!.disclosureMessage,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
            ],
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.trackingLabel),
              value: trackingEnabled,
              // FIXED: Direct toggle karne ke bajaye naye validation alert function se connect kar diya hai
              onChanged: _handleTrackingToggle,
            ),
            const SizedBox(height: 8),
            OverflowBar(
              spacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    await GeolocationService.tracker.requestPosition(Preferences.buildConfig());
                  },
                  child: Text(AppLocalizations.of(context)!.locationButton),
                ),
                FilledButton.tonal(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const StatusScreen()));
                  },
                  child: Text(AppLocalizations.of(context)!.statusButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.settingsTitle),
              titleTextStyle: Theme.of(context).textTheme.headlineMedium,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppLocalizations.of(context)!.urlLabel),
              subtitle: Text(Preferences.instance.getString(Preferences.url) ?? ''),
            ),
            const SizedBox(height: 8),
            OverflowBar(
              spacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: () async {
                    if (await PasswordService.authenticate(context) && mounted) {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                      setState(() {});
                    }
                  },
                  child: Text(AppLocalizations.of(context)!.settingsButton),
                ),
              ],
            ),
          ]
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/favicon.ico',
              height: 28,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.location_on, color: Colors.white, size: 24);
              },
            ),
            const SizedBox(width: 8),
            const Text(
              'Navis',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTrackingCard(),
            const SizedBox(height: 16),
            _buildSettingsCard(),
          ],
        ),
      ),
    );
  }
}
