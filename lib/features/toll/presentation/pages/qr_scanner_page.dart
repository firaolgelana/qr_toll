import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

// TODO: Make sure these import paths match your project structure!
import '../bloc/toll_bloc.dart';
import '../bloc/toll_event.dart';
import '../bloc/toll_state.dart';
import 'digital_receipt_page.dart';

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  // The controller manages the camera and scanner state
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
    torchEnabled: false,
  );

  bool _isProcessing = false; // Locks scanner while communicating with Supabase

  @override
  void dispose() {
    _scannerController.dispose(); // Always dispose controllers to free memory
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture capture) {
    if (_isProcessing) return; // If already processing a scan, do nothing

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? qrData = barcodes.first.rawValue;

      if (qrData != null) {
        setState(() {
          _isProcessing = true; // Lock the scanner
        });

        // Pause the camera so it stops scanning in the background
        _scannerController.stop();

        // 🔥 FIRE THE BLOC EVENT 🔥
        context.read<TollBloc>().add(ProcessScanEvent(qrData));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Wrap with BlocListener to handle Navigation and Dialogs based on state
    return BlocListener<TollBloc, TollState>(
      listener: (context, state) {
        if (state is TollEntrySuccess) {
          // 🟢 ENTRY SUCCESS: Show success message and go back to Dashboard
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Entry Successful! Gate is opening...'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
          Navigator.pop(context); // Go back to Dashboard
        } 
        else if (state is TollExitSuccess) {
          // 🟢 EXIT SUCCESS: Replace Scanner page with the Digital Receipt
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DigitalReceiptPage(
                entryStation: state.receipt.entryStation,
                exitStation: state.receipt.exitStation,
                distance: '${state.receipt.distanceKm} KM',
                fee: state.receipt.fee,
              ),
            ),
          );
        } 
        else if (state is TollError) {
          // 🔴 ERROR: Show dialog, let the user try again
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: const Row(
                  children:[
                    Icon(Icons.error_outline, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Scan Failed'),
                  ],
                ),
                content: Text(state.message),
                actions:[
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      setState(() {
                        _isProcessing = false; // Unlock scanner
                      });
                      _scannerController.start(); // Restart camera feed
                    },
                    child: const Text('Try Again'),
                  ),
                ],
              );
            },
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children:[
            // 1. The actual camera preview
            MobileScanner(
              controller: _scannerController,
              onDetect: _handleBarcode,
              errorBuilder: (context, error) {
                return const Center(
                  child: Text(
                    'Camera permission denied or camera error.',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              },
            ),
            
            // 2. The Custom Overlay (Semi-transparent with a clear center cutout)
            CustomPaint(
              painter: ScannerOverlayPainter(),
              child: const SizedBox.expand(),
            ),

            // 3. App Bar / Back Button
            Positioned(
              top: 50,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children:[
                  CircleAvatar(
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Text(
                    'Scan Toll Gate QR',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 40), // Balance the row
                ],
              ),
            ),

            // 4. Flashlight & Camera Switch Controls
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children:[
                  // Flashlight Toggle
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      color: Colors.white,
                      icon: ValueListenableBuilder(
                        valueListenable: _scannerController,
                        builder: (context, state, child) {
                          if (state.torchState == TorchState.on) {
                            return const Icon(
                              Icons.flash_on,
                              color: Colors.yellow,
                            );
                          }
                          return const Icon(Icons.flash_off, color: Colors.grey);
                        },
                      ),
                      iconSize: 32.0,
                      onPressed: () {
                        if (_scannerController.value.isInitialized) {
                          _scannerController.toggleTorch();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 40),

                  // Camera Facing Toggle
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      color: Colors.white,
                      icon: const Icon(Icons.flip_camera_ios),
                      iconSize: 32.0,
                      onPressed: () {
                        if (_scannerController.value.isInitialized) {
                          _scannerController.switchCamera();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),

            // 5. 🔥 LOADING OVERLAY 🔥
            // If the Bloc is loading, show a dark screen with a spinner
            BlocBuilder<TollBloc, TollState>(
              builder: (context, state) {
                if (state is TollLoading) {
                  return Container(
                    color: Colors.black.withOpacity(0.8), // Darkens the camera
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children:[
                          CircularProgressIndicator(color: Colors.blue),
                          SizedBox(height: 24),
                          Text(
                            'Verifying GPS & Processing...',
                            style: TextStyle(
                              color: Colors.white, 
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink(); // Show nothing if not loading
              },
            ),
          ],
        ),
      ),
    );
  }
}

// --- Custom Painter for the Scanner Overlay ---
class ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.6)
      ..style = PaintingStyle.fill;

    // Create a path for the whole screen
    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Calculate the center cutout rectangle
    final cutoutSize = size.width * 0.7; // 70% of screen width
    final cutoutRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: cutoutSize,
      height: cutoutSize,
    );

    // Create a path for the cutout with rounded corners
    final cutoutPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(cutoutRect, const Radius.circular(16)),
      );

    // Subtract the cutout from the background using Path.combine
    final finalPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      cutoutPath,
    );

    canvas.drawPath(finalPath, paint);

    // Optional: Draw corner borders for a high-tech scanner look
    final borderPaint = Paint()
      ..color = Colors.blue // Toll app primary color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    final double cornerLength = 30.0;

    // Top Left Corner
    canvas.drawLine(
      cutoutRect.topLeft,
      cutoutRect.topLeft + Offset(cornerLength, 0),
      borderPaint,
    );
    canvas.drawLine(
      cutoutRect.topLeft,
      cutoutRect.topLeft + Offset(0, cornerLength),
      borderPaint,
    );

    // Top Right Corner
    canvas.drawLine(
      cutoutRect.topRight,
      cutoutRect.topRight + Offset(-cornerLength, 0),
      borderPaint,
    );
    canvas.drawLine(
      cutoutRect.topRight,
      cutoutRect.topRight + Offset(0, cornerLength),
      borderPaint,
    );

    // Bottom Left Corner
    canvas.drawLine(
      cutoutRect.bottomLeft,
      cutoutRect.bottomLeft + Offset(cornerLength, 0),
      borderPaint,
    );
    canvas.drawLine(
      cutoutRect.bottomLeft,
      cutoutRect.bottomLeft + Offset(0, -cornerLength),
      borderPaint,
    );

    // Bottom Right Corner
    canvas.drawLine(
      cutoutRect.bottomRight,
      cutoutRect.bottomRight + Offset(-cornerLength, 0),
      borderPaint,
    );
    canvas.drawLine(
      cutoutRect.bottomRight,
      cutoutRect.bottomRight + Offset(0, -cornerLength),
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}