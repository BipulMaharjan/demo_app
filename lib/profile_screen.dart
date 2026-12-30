import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:project_demo/model/user_model.dart';
import 'package:project_demo/view/authentication/login_screen.dart';
import 'package:project_demo/viewmodel/image_view_model.dart';
import 'package:project_demo/viewmodel/user_view_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isLoggingOut = false;
  bool isUploadingPhoto = false;
  int selectedTab = 0;

  final Color instagramBlue = const Color(0xFF3797EF);
  final ImagePicker _picker = ImagePicker();

  String _profileImageUrl = '';
  File? _localImageFile;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUserProfile();
    });
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final savedImage = prefs.getString('profileImageUrl') ?? '';
    final uid =
        FirebaseAuth.instance.currentUser?.uid ?? prefs.getString('userId');

    if (savedImage.isNotEmpty && mounted) {
      setState(() {
        _profileImageUrl = savedImage;
      });
    }

    if (uid != null && uid.isNotEmpty && mounted) {
      final userVM = context.read<UserViewModel>();
      await userVM.getUserById(uid);

      if (!mounted) return;
      final fetchedUrl = userVM.users?.imageUrl ?? '';
      if (fetchedUrl.isNotEmpty) {
        setState(() {
          _profileImageUrl = fetchedUrl;
        });
        await prefs.setString('profileImageUrl', fetchedUrl);
      }
    }
  }

  Future<void> _pickAndUploadProfilePhoto(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image == null || !mounted) return;

      final file = File(image.path);
      setState(() {
        _localImageFile = file;
        isUploadingPhoto = true;
      });

      final imageVM = context.read<ImageViewModel>();
      final uploadedUrl = await imageVM.uploadImage(
        image.path,
        folder: 'profiles',
      );

      if (!mounted) return;

      if (uploadedUrl == null || uploadedUrl.isEmpty) {
        setState(() {
          isUploadingPhoto = false;
        });
        showMessage(
          imageVM.error ?? 'Failed to upload profile photo',
          isError: true,
        );
        return;
      }

      await _saveProfileImageUrl(uploadedUrl);

      if (!mounted) return;
      setState(() {
        _profileImageUrl = uploadedUrl;
        _localImageFile = null;
        isUploadingPhoto = false;
      });
      showMessage('Profile photo updated!');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isUploadingPhoto = false;
      });
      showMessage('Failed to update profile photo: $e', isError: true);
    }
  }

  Future<void> _removeProfilePhoto() async {
    setState(() {
      isUploadingPhoto = true;
    });

    try {
      await _saveProfileImageUrl('');
      if (!mounted) return;
      setState(() {
        _profileImageUrl = '';
        _localImageFile = null;
        isUploadingPhoto = false;
      });
      showMessage('Profile photo removed');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isUploadingPhoto = false;
      });
      showMessage('Failed to remove profile photo: $e', isError: true);
    }
  }

  Future<void> _saveProfileImageUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    if (url.isEmpty) {
      await prefs.remove('profileImageUrl');
    } else {
      await prefs.setString('profileImageUrl', url);
    }

    if (!mounted) return;

    final currentUser = FirebaseAuth.instance.currentUser;
    final uid = currentUser?.uid ?? prefs.getString('userId');

    if (uid != null && uid.isNotEmpty) {
      final userVM = context.read<UserViewModel>();
      final existingUser = userVM.users;

      if (existingUser != null) {
        final updatedUser = UserModel(
          id: existingUser.id,
          name: existingUser.name,
          address: existingUser.address,
          contact: existingUser.contact,
          email: existingUser.email,
          imageUrl: url,
        );
        await userVM.editProfile(uid, updatedUser);
        await userVM.getUserById(uid);
      } else {
        final newUser = UserModel(
          id: uid,
          name: currentUser?.displayName ?? 'Skinnyliciousmenu',
          address: '',
          contact: '',
          email: currentUser?.email ?? '',
          imageUrl: url,
        );
        await userVM.addUser(uid, newUser);
        await userVM.getUserById(uid);
      }
    }
  }

  void _showPhotoPickerOptions() {
    if (isUploadingPhoto) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Change Profile Photo',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickAndUploadProfilePhoto(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickAndUploadProfilePhoto(ImageSource.camera);
                },
              ),
              if (_profileImageUrl.isNotEmpty || _localImageFile != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text(
                    'Remove Current Photo',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _removeProfilePhoto();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileAvatar() {
    Widget avatarContent;

    if (_localImageFile != null) {
      avatarContent = Image.file(
        _localImageFile!,
        height: 85,
        width: 85,
        fit: BoxFit.cover,
      );
    } else if (_profileImageUrl.startsWith('http')) {
      avatarContent = CachedNetworkImage(
        height: 85,
        width: 85,
        fit: BoxFit.cover,
        imageUrl: _profileImageUrl,
        placeholder: (context, url) => const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        errorWidget: (context, url, error) => const CircleAvatar(
          radius: 42,
          backgroundColor: Color(0xFFEFEFEF),
          child: Icon(
            Icons.person,
            size: 45,
            color: Colors.grey,
          ),
        ),
      );
    } else {
      avatarContent = Image.asset(
        'assets/images/Screenshot 2026-07-05 130201.png',
        height: 85,
        width: 85,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const CircleAvatar(
            radius: 42,
            backgroundColor: Color(0xFFEFEFEF),
            child: Icon(
              Icons.person,
              size: 45,
              color: Colors.grey,
            ),
          );
        },
      );
    }

    return GestureDetector(
      onTap: _showPhotoPickerOptions,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),
            child: ClipOval(
              child: SizedBox(
                height: 85,
                width: 85,
                child: avatarContent,
              ),
            ),
          ),
          if (isUploadingPhoto)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              height: 26,
              width: 26,
              decoration: BoxDecoration(
                color: instagramBlue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.add,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Logout Function
  Future<void> logout() async {
    setState(() {
      isLoggingOut = true;
    });

    try {
      await FirebaseAuth.instance.signOut();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('userId');
      await prefs.remove('profileImageUrl');

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoggingOut = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void confirmLogout() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text(
            'Are you sure you want to logout?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : null,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = context.watch<UserViewModel>().users?.name;
    final displayName = (userName != null && userName.isNotEmpty)
        ? userName
        : 'Skinnyliciousmenu';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 15,
        title: Row(
          children: [
            Text(
              displayName,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 5),
            const Icon(
              Icons.keyboard_arrow_down,
              color: Colors.black,
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => showMessage('Create a new post'),
            icon: const Icon(
              Icons.add_box_outlined,
              color: Colors.black,
              size: 27,
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.menu,
              color: Colors.black,
              size: 27,
            ),
            onSelected: (value) {
              if (value == 'logout') {
                confirmLogout();
              } else {
                showMessage(value);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'Settings',
                child: Text('Settings'),
              ),
              const PopupMenuItem(
                value: 'Archive',
                child: Text('Archive'),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Text('Logout'),
              ),
            ],
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile information
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Profile Picture (Tap to change/upload)
                      _buildProfileAvatar(),

                      const SizedBox(width: 22),

                      // Statistics
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            buildStatistic('17', 'Posts'),
                            buildStatistic('700', 'Followers'),
                            buildStatistic('0', 'Following'),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  // Bio
                  Text(
                    displayName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 4),

                  const Text(
                    'life lately ✨\n'
                    'Creating memories and enjoying life ❤️',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Edit and Share buttons
                  Row(
                    children: [
                      Expanded(
                        child: profileButton(
                          'Edit profile',
                          _showPhotoPickerOptions,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: profileButton(
                          'Share profile',
                          () => showMessage('Share profile selected'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        height: 34,
                        width: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFEFEF),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => showMessage('Discover people'),
                          icon: const Icon(
                            Icons.person_add_alt_1,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Story Highlights
                  buildHighlights(),

                  const SizedBox(height: 15),
                ],
              ),
            ),

            const Divider(
              thickness: 0.7,
              color: Color(0xFFEAEAEA),
              height: 1,
            ),

            // Posts / Reels / Tagged tabs
            Row(
              children: [
                buildTab(Icons.grid_on, 0),
                buildTab(Icons.video_collection_outlined, 1),
                buildTab(Icons.person_pin_outlined, 2),
              ],
            ),

            // Selected tab content
            if (selectedTab == 0)
              buildPostsGrid()
            else if (selectedTab == 1)
              buildEmptyTab(
                Icons.video_collection_outlined,
                'No reels yet',
              )
            else
              buildEmptyTab(
                Icons.person_pin_outlined,
                'No tagged posts yet',
              ),

            // Logout
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoggingOut ? null : confirmLogout,
                  icon: isLoggingOut
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.logout),
                  label: Text(
                    isLoggingOut ? 'Logging out...' : 'Logout',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 13,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Profile statistics
  Widget buildStatistic(String number, String label) {
    return Column(
      children: [
        Text(
          number,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  // Profile buttons
  Widget profileButton(String title, VoidCallback onPressed) {
    return SizedBox(
      height: 34,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEFEFEF),
          foregroundColor: Colors.black,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(7),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // Story highlights
  Widget buildHighlights() {
    return SizedBox(
      height: 105,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          buildHighlight(
            'New',
            Icons.add,
            Colors.white,
            isNew: true,
          ),
          buildHighlight(
            'Memories',
            Icons.favorite,
            Colors.pink.shade100,
          ),
          buildHighlight(
            'Friends',
            Icons.people,
            Colors.orange.shade100,
          ),
          buildHighlight(
            'Travel',
            Icons.flight,
            Colors.blue.shade100,
          ),
          buildHighlight(
            'Life',
            Icons.camera_alt,
            Colors.purple.shade100,
          ),
        ],
      ),
    );
  }

  Widget buildHighlight(
    String title,
    IconData icon,
    Color color, {
    bool isNew = false,
  }) {
    return GestureDetector(
      onTap: () {
        showMessage(
          isNew ? 'Create a new highlight' : '$title highlight selected',
        );
      },
      child: Container(
        width: 78,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              child: CircleAvatar(
                radius: 29,
                backgroundColor: color,
                child: Icon(
                  icon,
                  color: Colors.black87,
                  size: 26,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  // Profile tabs
  Widget buildTab(IconData icon, int index) {
    final isSelected = selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedTab = index;
          });
        },
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? Colors.black : Colors.transparent,
                width: 1.5,
              ),
            ),
          ),
          child: Icon(
            icon,
            color: isSelected ? Colors.black : Colors.grey,
            size: 24,
          ),
        ),
      ),
    );
  }

  // Three-column posts grid
  Widget buildPostsGrid() {
    // Placeholder tiles until real post images are connected.
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: 9,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemBuilder: (context, index) {
        final icons = [
          Icons.photo_camera,
          Icons.landscape,
          Icons.favorite,
          Icons.coffee,
          Icons.flight,
          Icons.people,
          Icons.sunny,
          Icons.music_note,
          Icons.star,
        ];

        final colors = [
          Colors.blueGrey.shade100,
          Colors.orange.shade100,
          Colors.pink.shade100,
          Colors.brown.shade100,
          Colors.blue.shade100,
          Colors.purple.shade100,
          Colors.amber.shade100,
          Colors.teal.shade100,
          Colors.red.shade100,
        ];

        return GestureDetector(
          onTap: () => showMessage('Post ${index + 1} selected'),
          child: Container(
            color: colors[index],
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    icons[index],
                    size: 35,
                    color: Colors.black38,
                  ),
                ),
                const Positioned(
                  right: 7,
                  top: 7,
                  child: Icon(
                    Icons.collections,
                    size: 17,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Empty state for other tabs
  Widget buildEmptyTab(IconData icon, String message) {
    return SizedBox(
      height: 260,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 45,
              color: Colors.black,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Content will appear here.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
