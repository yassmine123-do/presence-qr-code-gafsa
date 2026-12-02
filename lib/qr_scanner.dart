import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScanner extends StatefulWidget{
  const QrScanner({super.key});

  @override
  State<QrScanner> createState() => _QrScannerState();
 
}
class _QrScannerState extends State<QrScanner>{
  bool isScanned = false;

  void onDetect(BarcodeCapture capture){
    if (isScanned) return;

    final String? code = capture.barcodes.first.rawValue;
    if (code == null) return;

    setState(() {
      isScanned = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('QR code détecté : $code'),
        duration: const Duration(seconds: 2),
        ),
    );
  }
  @override

  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner QR code'),
        backgroundColor: const Color(0xFF173F78),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Text('Placer le QR code devant le caméra',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: MobileScanner(
              onDetect: onDetect,
            ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                onPressed: (){
                  setState(() {
                    isScanned = false;
                  });

                },
                child: const Text('Scanner a nouveaau'),
                ),
                ),
        ],
      ),
    );
  }
}