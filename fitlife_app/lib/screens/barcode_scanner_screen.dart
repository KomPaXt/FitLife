import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../data/app_data.dart';
import 'premium_screen.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({super.key});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  bool isScanned = false;

  @override
  Widget build(BuildContext context) {
    final canUsePremium = AppData.canUsePremiumFeatures();

      if (!canUsePremium) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Scan Food Barcode'),
            backgroundColor: const Color(0xFFF8F5FF),
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Premium Feature 🔒',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text('Upgrade to use barcode scanner'),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PremiumScreen(),
                      ),
                    );
                  },
                  child: const Text('Go Premium'),
                )
              ],
            ),
          ),
        );
      }

      return Scaffold(
        appBar: AppBar(
          title: const Text('Scan Food Barcode'),
          backgroundColor: const Color(0xFFF8F5FF),
        ),
        body: MobileScanner(
          onDetect: (capture) {
            if (isScanned) return;

            final barcode = capture.barcodes.first.rawValue;

            if (barcode == null) return;

            setState(() {
              isScanned = true;
            });

            Navigator.pop(context, barcode);
          },
        ),
      );
    }
}