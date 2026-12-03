import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class QrScanner extends StatefulWidget{
  const QrScanner({super.key});

  @override
  State<QrScanner> createState() => _QrScannerState();
 
}
class _QrScannerState extends State<QrScanner>{
  bool isScanned = false;
  bool isLoading = false;

  Future<void> onDetect(BarcodeCapture capture) async{
     if (isScanned || isLoading) return;
     if (capture.barcodes.isEmpty) return;

    final String? code = capture.barcodes.first.rawValue;
    if (code == null || code.isEmpty) return;

    setState(() {
      isScanned = true;
      isLoading = true;
    });
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Veuillez vous connecter.');
      }
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!userDoc.exists ||
          userDoc.data()?['role'] != 'etudiant' ||
          userDoc.data()?['actif'] != true) {
        throw Exception('Compte étudiant invalide ou désactivé.');
      }
       final sessionDoc = await FirebaseFirestore.instance
          .collection('sessions')
          .doc(code)
          .get();
      if (!sessionDoc.exists ||
          sessionDoc.data()?['status'] != 'active') {
        throw Exception('Séance introuvable ou terminée.');
      }
      final attendanceId = '${code}_${user.uid}';
      final attendanceRef = FirebaseFirestore.instance
          .collection('attendances')
          .doc(attendanceId);
      final existingAttendance = await attendanceRef.get();
       if (existingAttendance.exists) {
        throw Exception('Votre présence est déjà enregistrée.');
      }
      await attendanceRef.set({
        'sessionId': code,
        'studentId': user.uid,
        'studentEmail': user.email,
        'subject': sessionDoc.data()?['subject'],
        'group': sessionDoc.data()?['group'],
        'scannedAt': FieldValue.serverTimestamp(),
        'status': 'present',
          });
          if (!mounted) return;

          ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Présence enregistré avec succé !'),
        backgroundColor: Colors.green,
        ),
    );

    }catch (e){
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }

    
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