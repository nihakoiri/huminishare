import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'common_widget.dart';

class RequestHelpScreen extends StatefulWidget {
  const RequestHelpScreen({super.key});

  @override
  State<RequestHelpScreen> createState() => _RequestHelpScreenState();
}

class _RequestHelpScreenState extends State<RequestHelpScreen> {
  final _problemController = TextEditingController();
  final _contactController = TextEditingController();

  PlatformFile? _pickedFile;
  bool _isUploading = false;
  final supabase = Supabase.instance.client;

  Future<void> _handleLogout() async {
    try {
      await supabase.auth.signOut();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Logout failed: $e")),
      );
    }
  }

  Future<void> _pickDocument() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );

    if (result != null) {
      setState(() {
        _pickedFile = result.files.first;
      });
    }
  }

  Future<void> _submitRequest() async {
    if (_problemController.text.isEmpty || _contactController.text.isEmpty || _pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all fields!")));
      return;
    }

    setState(() => _isUploading = true);

    try {
      final user = supabase.auth.currentUser;
      final fileName = '${user!.id}_${DateTime.now().millisecondsSinceEpoch}.pdf';

      if (kIsWeb) {
        await supabase.storage.from('verification_docs').uploadBinary(
          fileName,
          _pickedFile!.bytes!,
          fileOptions: const FileOptions(contentType: 'application/pdf'),
        );
      } else {
        final file = File(_pickedFile!.path!);
        await supabase.storage.from('verification_docs').upload(fileName, file);
      }

      await supabase.from('HelpRequests').insert({
        'user_id': user.id,
        'problem_description': _problemController.text,
        'contact_number': _contactController.text.trim(),
        'document_url': fileName,
        'status': 'Pending',
      });

      if (mounted) {
        _problemController.clear();
        _contactController.clear();
        setState(() => _pickedFile = null);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Request Submitted Successfully!")));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text("REQUEST FOR HELP", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,































































        backgroundColor: const Color(0xFF1E88E5),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05, vertical: 20),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                  'assets/images/help.jpg',
                  height: screenHeight * 0.3,
                  width: double.infinity,
                  fit: BoxFit.cover
              ),
            ),

            SizedBox(height: screenHeight * 0.03),

            UniversalInput(
              controller: _problemController,
              label: "Describe your problem here...",
              icon: Icons.description_outlined,
              maxLines: 4,
            ),
            const SizedBox(height: 15),

            UniversalInput(
              controller: _contactController,
              label: "Your Contact Number",
              icon: Icons.phone,
            ),
            const SizedBox(height: 20),

            InkWell(
              onTap: _pickDocument,
              child: Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFF1E88E5), style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(15),
                  color: Colors.blue.withOpacity(0.05),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.picture_as_pdf, color: Colors.red),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _pickedFile == null ? "Upload Verification PDF" : "File: ${_pickedFile!.name}",
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: screenWidth * 0.04),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: screenHeight * 0.04),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _submitRequest,
                style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(15),
                    backgroundColor: const Color(0xFF1E88E5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                ),
                child: _isUploading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                    "Submit Request",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.bold
                    )
                ),
              ),
            ),

            const SizedBox(height: 15),

            TextButton.icon(
              onPressed: _handleLogout,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text("Logout", style: TextStyle(color: Colors.red, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}