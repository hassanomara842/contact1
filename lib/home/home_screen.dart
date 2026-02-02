import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:contan/colors.dart';
import 'package:contan/images.dart';

class User {
  final String name;
  final String email;
  final String phone;
  final String? imagePath;

  User({required this.name, required this.email, required this.phone, this.imagePath});
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<User> _users = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  File? _selectedImage;

  Future<void> _pickImage(StateSetter setModalState) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 85,
      );

      if (image != null) {
        setModalState(() {
          _selectedImage = File(image.path);
        });
        setState(() {});
      }
    } catch (e) {
      debugPrint("Picker Error: $e");
    }
  }

  void _addUser() {
    if (_nameController.text.isNotEmpty && _emailController.text.isNotEmpty && _phoneController.text.isNotEmpty) {
      setState(() {
        _users.add(User(
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          imagePath: _selectedImage?.path,
        ));
      });
      _nameController.clear();
      _emailController.clear();
      _phoneController.clear();
      _selectedImage = null;
      Navigator.pop(context);
    }
  }

  void _deleteLastUser() {
    if (_users.isNotEmpty) {
      setState(() {
        _users.removeLast();
      });
    }
  }

  void _deleteUser(int index) {
    setState(() {
      _users.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBlue,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(AppImages.route, height: 40),
              const SizedBox(height: 16),
              Expanded(
                child: _users.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(AppImages.listPurple),
                            const SizedBox(height: 16),
                            const Text(
                              "There is No Contacts Added Here",
                              style: TextStyle(color: AppColors.gold, fontSize: 20, fontWeight: FontWeight.w500),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.6,
                        ),
                        itemCount: _users.length,
                        itemBuilder: (context, index) => _buildUserCard(_users[index], index),
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_users.isNotEmpty)
            FloatingActionButton(
              heroTag: "delete",
              onPressed: _deleteLastUser,
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
          const SizedBox(height: 10),
          if (_users.length < 6)
            FloatingActionButton(
              heroTag: "add",
              onPressed: () => _showAddUserBottomSheet(context),
              backgroundColor: AppColors.gold,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.add, color: AppColors.darkBlue, size: 32),
            ),
        ],
      ),
    );
  }

  Widget _buildUserCard(User user, int index) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.gold,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: user.imagePath != null
                      ? Image.file(File(user.imagePath!), width: double.infinity, fit: BoxFit.cover)
                      : Image.asset(AppImages.model1, width: double.infinity, fit: BoxFit.cover),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(8)),
                    child: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.darkBlue, fontSize: 12)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.email, size: 14, color: AppColors.darkBlue),
                      const SizedBox(width: 4),
                      Expanded(child: Text(user.email, style: const TextStyle(fontSize: 10, color: AppColors.darkBlue), overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 14, color: AppColors.darkBlue),
                      const SizedBox(width: 4),
                      Text(user.phone, style: const TextStyle(fontSize: 10, color: AppColors.darkBlue)),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    height: 30,
                    child: ElevatedButton.icon(
                      onPressed: () => _deleteUser(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: EdgeInsets.zero,
                      ),
                      icon: const Icon(Icons.delete, size: 14, color: Colors.white),
                      label: const Text("Delete", style: TextStyle(color: Colors.white, fontSize: 12)),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  void _showAddUserBottomSheet(BuildContext context) {
    _selectedImage = null; 
    _nameController.clear();
    _emailController.clear();
    _phoneController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.darkBlue,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 16, right: 16, top: 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => _pickImage(setModalState),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        width: 130, height: 130,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25), 
                          border: Border.all(color: AppColors.white),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: _selectedImage != null
                              ? Image.file(_selectedImage!, fit: BoxFit.cover)
                              : Image.asset(AppImages.imageNotPreview, fit: BoxFit.contain),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_nameController.text.isEmpty ? "User Name" : _nameController.text, style: const TextStyle(color: AppColors.white, fontSize: 18)),
                          const Divider(color: AppColors.white),
                          Text(_emailController.text.isEmpty ? "example@email.com" : _emailController.text, style: const TextStyle(color: AppColors.white, fontSize: 14)),
                          const Divider(color: AppColors.white),
                          Text(_phoneController.text.isEmpty ? "+200000000000" : _phoneController.text, style: const TextStyle(color: AppColors.white, fontSize: 14)),
                        ],
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 24),
                _buildTextField(hint: "Enter User Name", controller: _nameController, onChanged: (v) => setModalState(() {})),
                const SizedBox(height: 12),
                _buildTextField(hint: "Enter User Email", controller: _emailController, onChanged: (v) => setModalState(() {})),
                const SizedBox(height: 12),
                _buildTextField(hint: "Enter User Phone", controller: _phoneController, onChanged: (v) => setModalState(() {})),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _addUser,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.gold, minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: const Text("Enter user", style: TextStyle(color: AppColors.darkBlue, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({required String hint, required TextEditingController controller, Function(String)? onChanged}) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(color: AppColors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.white),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.white)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.white)),
      ),
    );
  }
}
