import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:untitled/screens/payment.dart';
import 'package:untitled/screens/signIn.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/home_provider.dart';
import '../providers/incognito_provider.dart';
import '../providers/theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _image;
  String? _fullName;
  String? _imageUrl;
  @override
  void initState() {
    super.initState();
    _loadUserData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<IncognitoProvider>().loadIncognitoStatus();
    });
  }

  Future<void> _loadUserData() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) return;
    try {
      final response = await supabase
          .from('profiles')
          .select('full_name, avatar_url')
          .eq('id', user.id)
          .single();
      if (mounted) {
        setState(() {
          _fullName = response['full_name'] ?? 'User';
          _imageUrl = response['avatar_url'];
        });
      }
    } catch (e) {
      debugPrint('Error loading user data: $e');
      if (mounted) {
        setState(() {
          _fullName = 'User';
          _imageUrl = null;
        });
      }
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile == null) return;

    final imageFile = File(pickedFile.path);
    final user = Supabase.instance.client.auth.currentUser;

    setState(() {
      _image = imageFile;
    });

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("No user logged in."),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final filePath =
          "avatars/${user.id}_${DateTime.now().millisecondsSinceEpoch}.png";

      // Upload
      await Supabase.instance.client.storage.from('avatars').upload(
        filePath,
        imageFile,
        fileOptions: const FileOptions(upsert: true),
      );

      // Get public URL
      final publicUrl =
      Supabase.instance.client.storage.from('avatars').getPublicUrl(filePath);

      final refreshedUrl =
          "$publicUrl?ts=${DateTime.now().millisecondsSinceEpoch}";

      await Supabase.instance.client
          .from('profiles')
          .update({'avatar_url': refreshedUrl})
          .eq('id', user.id);
      await _loadUserData();
      final updated = await Supabase.instance.client
          .from('profiles')
          .update({'avatar_url': refreshedUrl})
          .eq('id', user.id)
          .select();
      print("Updated row: $updated");


      if (!mounted) return;

      setState(() {
        _imageUrl = refreshedUrl;
      });

      context.read<HomeProvider>().updateAvatar(refreshedUrl);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Image uploaded successfully"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print("Upload error: $e"); // Debug
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Upload failed: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showBottomSheet(
    BuildContext context,
    String title,
    Widget Function(BuildContext) contentBuilder, // dynamic content
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Color(0xFFFFE0E9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      builder: (context) {
        final height = MediaQuery.of(context).size.height * 0.8;

        return SizedBox(
          height: height,
          child: Column(
            children: [
              Expanded(
                child: contentBuilder(context), // allows custom design
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isIncognito = context.watch<IncognitoProvider>().isIncognito;
    ImageProvider? imageProvider;
    if (_image != null) {
      imageProvider = FileImage(_image!);
    } else if (_imageUrl != null) {
      imageProvider = NetworkImage(_imageUrl!);
    }
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: AppBar(
          backgroundColor: Color(0xFFE574BC),
          title: Row(
            children: [
              Text("Your Account", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Padding(
          padding: EdgeInsetsGeometry.only(left: 2, top: 20),
          child: Column(
            children: [
              Row(
                children: [
                  SizedBox(width: 14),
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 33,
                      backgroundImage: imageProvider,
                      child: imageProvider == null
                          ? Icon(Icons.camera_alt, color: Colors.white)
                          : null,
                    ),
                  ),
                  SizedBox(width: 17),
                  Column(
                    children: [
                      Text(
                        _fullName ?? "Loading...",
                        style: TextStyle(fontSize: 18),
                      ),
                    ],
                  ),
                ],
              ),
              Divider(),
              ListItem(
                icon: Icons.mobile_screen_share,
                label: "Share Profile",
                onTap: () => _showBottomSheet(
                  context,
                  "Share My Profile",
                   (ctx) => ShareProfile(),
                  ),
                ),
              Consumer<IncognitoProvider>(
                builder: (context, incognitoProvider, _) {
                  return ListItem(
                    icon: incognitoProvider.isIncognito
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    label: incognitoProvider.isIncognito
                        ? "Turn off Incognito"
                        : "Turn on Incognito",
                    onTap: () {
                      incognitoProvider.toggleIncognito();
                    },
                  );
                },
              ),
              ListItem(
                icon: Icons.person_add_alt_outlined,
                label: "Add account",
                onTap: () => _showBottomSheet(
                  context,
                  "Add Account",
                  (ctx) => AddAccountScreen(),
                ),
              ),
              Divider(),
              ListItem(
                icon: FontAwesomeIcons.youtube,
                label: "Upgrade to premium",
                onTap: () => _showBottomSheet(
                  context,
                  "Upgrade to premium",
                  (ctx) => premiumScreen(),
                ),
              ),
              ListItem(
                icon: Icons.monetization_on_outlined,
                label: "purchases and memberships",
                onTap: () => _showBottomSheet(
                  context,
                  "Your memeberships",
                  Text("This is your channel popup")
                      as Widget Function(BuildContext p1),
                ),
              ),
              ListItem(
                icon: Icons.camera_alt_rounded,
                label: "Scan QR Code",
                onTap: () => _showBottomSheet(
                  context,
                  "Scan QR Code",
                    (ctx) => ScanQrCodeScreen(),
                ),
              ),
              Divider(),
              ListItem(
                icon: Icons.settings_outlined,
                label: "Settings",
                onTap: () => _showBottomSheet(
                  context,
                  "Settings",
                  (ctx) => SettingScreen(),
                ),
              ),
              ListItem(
                // chatbot
                icon: Icons.help_outline_outlined,
                label: "Help ",
                onTap: () => _showBottomSheet(context, "Help", (ctx) => Help()),
              ),
              ListItem(
                icon: Icons.feedback_outlined,
                label: "Feedback",
                onTap: () => _showBottomSheet(
                  context,
                  "Feedback",
                  (ctx) => FeedbackPage(),
                ),
              ),
              Divider(),
              ListItem(
                icon: Icons.logout,
                label: "Logout",
                onTap: () async {
                  final shouldLogout = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(
                        "Logout",
                        style: TextStyle(color: Colors.grey[800]),
                      ),
                      content: Text(
                        "Are you sure you want to log out?",
                        style: TextStyle(color: Colors.grey[800]),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.of(ctx).pop(false), // Cancel
                          child: Text(
                            "Cancel",
                            style: TextStyle(color: Colors.grey[800]),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          child: const Text(
                            "Confirm",
                            style: TextStyle(color: Colors.green),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (shouldLogout == true) {
                    await Supabase.instance.client.auth.signOut();
                    if (!context.mounted) return;
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => SignInScreen()),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class ShareProfile extends StatefulWidget{
  @override
  _ShareProfileState createState() => _ShareProfileState();
}

class _ShareProfileState extends State<ShareProfile>{
  final supabase = Supabase.instance.client;
  Map<String, dynamic>? profile;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = supabase.auth.currentUser;
    if (user == null) {
      setState(() {
        isLoading = false;
      });
      return;
    }

    final response = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    setState(() {
      profile = response;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (profile == null) {
      return const Scaffold(
        body: Center(child: Text("No profile found")),
      );
    }

    // Encode profile info for QR
    final qrData = {
      "id": profile!['id'],
      "name": profile!['name'],
      "email": profile!['email'],
      "imageUrl": profile!['image_url'],
    }.toString();

    return Scaffold(
      appBar: AppBar(title: const Text("Share Profile")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            QrImageView(
              data: qrData,
              version: QrVersions.auto,
              size: 250,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 20),
            Text(
              profile!['full_name'] ?? "Unknown",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            if (profile!['email'] != null) ...[
              const SizedBox(height: 8),
              Text(profile!['email']),
            ],
            const SizedBox(height: 40),
            const Text(
              "Let your friend scan this QR to get your profile",
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class ScanQrCodeScreen extends StatefulWidget {
  const ScanQrCodeScreen({super.key});

  @override
  State<ScanQrCodeScreen> createState() => _ScanQrCodeScreenState();
}

class _ScanQrCodeScreenState extends State<ScanQrCodeScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool isProcessing = false;
  Map<String, dynamic>? scannedProfile;

  @override
  void reassemble() {
    super.reassemble();
    if (controller != null) {
      if (Platform.isAndroid) {
        controller!.pauseCamera();
      }
      controller!.resumeCamera();
    }
  }


  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  Future<void> _fetchProfile(String rawData) async {
    try {
      setState(() => isProcessing = true);
      final userId = _extractUserId(rawData);
      if (userId == null) {
        throw Exception("Invalid QR code");
      }

      final response = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      setState(() {
        scannedProfile = response;
        isProcessing = false;
      });

      controller?.pauseCamera();
    } catch (e) {
      setState(() => isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.toString()}")),
      );
    }
  }

  String? _extractUserId(String data) {
    final match = RegExp(r'id:\s*([a-zA-Z0-9-]+)').firstMatch(data);
    return match != null ? match.group(1) : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Scan QR Code")),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: SizedBox(
              width: double.infinity,
              child: QRView(
                key: qrKey,
                onQRViewCreated: (ctrl) {
                  controller = ctrl;
                  print("✅ Camera initialized"); // Debug
                  ctrl.scannedDataStream.listen((scanData) {
                    if (!isProcessing && scannedProfile == null) {
                      _fetchProfile(scanData.code ?? "");
                    }
                  });
                },
              ),
            ),
          ),

          Expanded(
            flex: 2,
            child: Center(
              child: isProcessing
                  ? const CircularProgressIndicator()
                  : scannedProfile == null
                  ? const Text("Scan a QR code to see profile")
                  : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    scannedProfile!['name'] ?? "Unknown",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (scannedProfile!['email'] != null) ...[
                    const SizedBox(height: 8),
                    Text(scannedProfile!['email']),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ListItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const ListItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<ListItem> createState() => _ListItemState();
}

class _ListItemState extends State<ListItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 24,
                color: _isHovered ? Colors.grey : Colors.black,
              ),
              SizedBox(width: 16),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 16,
                  color: _isHovered ? Colors.grey : Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class Help extends StatefulWidget {
  const Help({super.key});

  @override
  State<Help> createState() => _HelpState();
}

class _HelpState extends State<Help> {
  int? expandedIndex = 1;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: Column(
        children: [
          GestureDetector(
            child: Container(
              padding: EdgeInsets.all(12), // FIXED HERE
              height: 75,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              margin: EdgeInsets.only(top: 10, left: 18, right: 18),
              width: double.infinity,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey[200],
                    child: Icon(Icons.call, color: Colors.blueAccent),
                  ),
                  SizedBox(width: 10), // optional spacing
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Our 24x7 Customer Service",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ), // FIXED COLOR
                      ),
                      Text(
                        "02227610846",
                        style: TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                        ), // FIXED COLOR
                      ),
                    ],
                  ),
                ],
              ),
            ),
            onTap: () {
              showCupertinoModalPopup(
                context: context,
                builder: (context) => CupertinoActionSheet(
                  actions: [
                    CupertinoActionSheetAction(
                      onPressed: () async {
                        Navigator.pop(context);
                        final Uri phoneUri = Uri(
                          scheme: 'tel',
                          path: '02227610846',
                        );
                        if (await canLaunchUrl(phoneUri)) {
                          await launchUrl(
                            phoneUri,
                            mode: LaunchMode.externalApplication,
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Could not launch dialer')),
                          );
                        }
                      },
                      child: Text(
                        "Call 02227610846",
                        style: TextStyle(color: Colors.blueAccent),
                      ),
                    ),
                  ],
                  cancelButton: CupertinoActionSheetAction(
                    isDefaultAction: true,
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Cancel",
                      style: TextStyle(color: Colors.blueAccent),
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 10),
          GestureDetector(
            child: Container(
              padding: EdgeInsets.all(12), // FIXED HERE
              height: 75,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              margin: EdgeInsets.only(top: 10, left: 18, right: 18),
              width: double.infinity,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.grey[200],
                    child: Icon(Icons.mail, color: Colors.blueAccent),
                  ),
                  SizedBox(width: 10), // optional spacing
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Write us at",
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ), // FIXED COLOR
                      ),
                      Text(
                        "SoisBelle@gmail.com",
                        style: TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                        ), // FIXED COLOR
                      ),
                    ],
                  ),
                ],
              ),
            ),
            onTap: () async {
              final Uri emailUri = Uri(
                scheme: 'mailto',
                path: 'SoisBelle@gmail.com',
                queryParameters: {'subject': 'Hello', 'body': 'Hi Sois Belle,'},
              );

              if (await canLaunchUrl(emailUri)) {
                await launchUrl(emailUri, mode: LaunchMode.externalApplication);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Could not open mail app')),
                );
              }
            },
          ),
          SizedBox(height: 30),
          Text(
            "Frequently Asked Questions",
            style: TextStyle(color: Colors.grey[700]),
          ),
          Expanded(
            // Make sure this is inside a widget with bounded height like Scaffold or Container
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildfaqItem(
                  index: 0,
                  question: "What is Sois Belle?",
                  answer: [
                    "Sois Belle is a video-sharing platform dedicated to celebrating and empowering the feminine spirit. We curate and host a wide range of content focusing on topics like beauty, wellness, fashion, lifestyle, and personal growth, creating a positive and inspiring space for our community.",
                  ],
                ),
                _buildfaqItem(
                  index: 1,
                  question: "What kind of videos can I find on Sois Belle?",
                  answer: [
                    "You'll discover a diverse collection of videos made for and by women. This includes everything from makeup tutorials and skincare routines to fitness guides, motivational talks, DIY projects, and heartfelt vlogs. Our goal is to be your go-to source for inspiration, information, and entertainment.",
                  ],
                ),
                _buildfaqItem(
                  index: 2,
                  question: "Is the content on Sois Belle free to watch?",
                  answer: [
                    "Yes! All the videos on our platform are completely free to watch. We believe in making inspiring and helpful content accessible to everyone",
                  ],
                ),
                _buildfaqItem(
                  index: 3,
                  question: "How can I find videos I'm interested in?",
                  answer: [
                    "You can use the search bar to look for specific topics, creators, or keywords. You can also browse our curated categories and check out the trending section to see what's popular in the community right now. The more you watch, the better our recommendations will get!",
                  ],
                ),
                _buildfaqItem(
                  index: 4,
                  question:
                      "How do you ensure the community stays positive and safe?",
                  answer: [
                    "We are deeply committed to maintaining a safe, respectful, and supportive environment. We have strict community guidelines that prohibit bullying, harassment, and hateful content. We also have easy-to-use tools for you to report any videos or comments that violate our policies, and our moderation team works diligently to review reports",
                  ],
                ),
                _buildfaqItem(
                  index: 5,
                  question: "Can I create my own channel and upload videos?",
                  answer: [
                    "Absolutely! We encourage you to share your voice and creativity. Simply sign up for an account, create your channel, and you can start uploading your own videos to inspire the community.",
                  ],
                ),
                _buildfaqItem(
                  index: 6,
                  question:
                      "How can I get in touch if I have a problem or a question?",
                  answer: [
                    "If you can't find the answer to your question here, please visit our Contact us page. Our support team is always happy to help you with any issues or feedback you may have.",
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildfaqItem({
    required int index,
    required String question,
    List<String>? answer,
  }) {
    bool isExpanded = expandedIndex == index;
    return Container(
      margin: EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey[300]!, width: 1)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: Key('faq_$index'),
          initiallyExpanded: isExpanded,
          onExpansionChanged: (expanded) {
            setState(() {
              expandedIndex = expanded ? index : null;
            });
          },
          tilePadding: EdgeInsets.symmetric(vertical: 8),
          childrenPadding: EdgeInsets.only(bottom: 16),
          title: Text(
            question,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          trailing: Icon(
            isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            color: Colors.grey[600],
            size: 24,
          ),
          children: answer != null
              ? [
                  Padding(
                    padding: EdgeInsets.only(right: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: answer
                          .map(
                            (step) => Padding(
                              padding: EdgeInsets.only(bottom: 8),
                              child: Text(
                                step,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                  height: 1.4,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ]
              : [],
        ),
      ),
    );
  }
}

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  _FeedbackPageState createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  String selectedRating = '';
  bool? Performance;
  bool? Content;
  bool? UserInterface;
  TextEditingController feedbackController = TextEditingController();

  final supabase = Supabase.instance.client;
  final ratings = [
    {"emoji": "😡", "label": "Angry"},
    {"emoji": "🙁", "label": "Bad"},
    {"emoji": "😑", "label": "Neutral"},
    {"emoji": "🙂", "label": "Good"},
    {"emoji": "😍", "label": "Love it"},
  ];

  Future<void> submitFeedback() async {
    try {
      await supabase.from('feedback').insert({
        'rating': selectedRating,
        'Performance': Performance,
        'Content': Content,
        'UserInterface': UserInterface,
        'feedback': feedbackController.text,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Feedback submitted successfully')),
      );

      // Optional: clear form after success
      setState(() {
        selectedRating = '';
        Performance = null;
        Content = null;
        UserInterface = null;
        feedbackController.clear();
      });
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit feedback: $error')),
      );
    }
  }

  Widget thumbsRow(String label, bool? value, ValueChanged<bool?> onChanged) {
    return Row(
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 18)),
        Spacer(),
        IconButton(
          icon: Icon(
            Icons.thumb_up_alt_outlined,
            color: value == true ? Colors.blue : Colors.grey,
          ),
          onPressed: () => onChanged(true),
        ),
        IconButton(
          icon: Icon(
            Icons.thumb_down_alt_outlined,
            color: value == false ? Colors.red : Colors.grey,
          ),
          onPressed: () => onChanged(false),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Feedback",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 30,
                ),
              ),
              SizedBox(height: 15),
              Text(
                "How would you rate our app?",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ratings.map((item) {
                  final isSelected = selectedRating == item["label"]!;
                  return GestureDetector(
                    onTap: () {
                      setState(() => selectedRating = item["label"]!);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(
                              8,
                            ), // space inside circle
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(
                                      color: Colors.blueAccent,
                                      width: 2,
                                    )
                                  : null, // optional border
                            ),
                            child: Text(
                              item["emoji"]!,
                              style: TextStyle(fontSize: 28),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item["label"]!,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.blueAccent
                                  : Colors.transparent,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 20),
              Text(
                "Would you tell us a little more about your experience",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              SizedBox(height: 10),
              thumbsRow(
                "Performance",
                Performance,
                (value) => setState(() => Performance = value),
              ),
              Divider(),
              thumbsRow(
                "Content",
                Content,
                (value) => setState(() => Content = value),
              ),
              Divider(),
              thumbsRow(
                "User Interface",
                UserInterface,
                (value) => setState(() => UserInterface = value),
              ),
              Divider(),
              SizedBox(height: 20),
              Text(
                "Comment (Optional)",
                style: TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: feedbackController,
                decoration: InputDecoration(
                  hintText: "Enter your feedback here",
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: submitFeedback,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    "Submit Feedback",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool _isLoading = false;

  Widget _buildSettingItem(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(label, style: const TextStyle(fontSize: 16)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey[600]),
      onTap: onTap,
    );
  }

  void _showCustomDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text(
                    "OK",
                    style: TextStyle(color: Colors.blue, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _fetchAndShowEmail() async {
    setState(() => _isLoading = true);

    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (userId == null) {
      setState(() => _isLoading = false);
      _showCustomDialog("Error", "No user is logged in.");
      return;
    }

    try {
      final response = await Supabase.instance.client
          .from('users')
          .select('email')
          .eq('id', userId)
          .single();

      setState(() => _isLoading = false);

      if (response['email'] != null) {
        _showCustomDialog("Your Email", response['email']);
      } else {
        _showCustomDialog("Error", "Email not found.");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showCustomDialog("Error", "Failed to fetch email: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          ListView(
            children: [
              _buildSettingItem(Icons.email, "Email", _fetchAndShowEmail),
              _buildSettingItem(Icons.person, "Username", () {}),
              _buildSettingItem(Icons.language, "Language", () {}),
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode), // icon on the left
                title: const Text("Dark Mode"),
                value: Provider.of<ThemeProvider>(context).isDarkMode,
                onChanged: (value) {
                  Provider.of<ThemeProvider>(
                    context,
                    listen: false,
                  ).toggleTheme(value);
                },
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.3),
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

class AddAccountScreen extends StatefulWidget {
  const AddAccountScreen({Key? key}) : super(key: key);

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  File? _selectedImage;

  final _picker = ImagePicker();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage(File file) async {
    try {
      final fileName = "${DateTime.now().millisecondsSinceEpoch}.jpg";

      await Supabase.instance.client.storage
          .from('avatars')
          .upload(fileName, file);

      return Supabase.instance.client.storage
          .from('avatars')
          .getPublicUrl(fileName);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Image upload failed: $e")));
      return null;
    }
  }

  Future<void> _saveAccount() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    try {
      // Sign up user
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );

      final newUser = response.user;
      if (newUser == null) {
        throw Exception("Failed to create new user");
      }

      // Upload avatar if available
      String? avatarUrl;
      if (_selectedImage != null) {
        avatarUrl = await _uploadImage(_selectedImage!);
      }

      // Insert into profiles table
      await Supabase.instance.client.from('profiles').insert({
        'user_id': newUser.id, // must match policy with auth.uid()
        'full_name': name,
        'email': email,
        'avatar_url': avatarUrl ?? '',
      });

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("New account created successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    String? errorText,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          obscureText: isPassword,
          onChanged: onChanged,
          decoration: InputDecoration(
            labelText: labelText,
            hintText: hintText,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.grey,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : Colors.black87,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Colors.red),
            ),
            prefixIcon: Icon(icon, color: Colors.grey),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12.0, top: 4.0),
            child: Text(
              errorText,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 40,
                backgroundImage: _selectedImage != null
                    ? FileImage(_selectedImage!)
                    : null,
                child: _selectedImage == null
                    ? const Icon(Icons.add_a_photo, size: 30)
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _nameController,
              labelText: "Full Name",
              hintText: "Enter your full name",
              icon: CupertinoIcons.person,
            ),
            SizedBox(height: 20),
            _buildTextField(
              controller: _emailController,
              labelText: "Email",
              hintText: "Enter your email",
              icon: CupertinoIcons.mail,
            ),
            SizedBox(height: 20),
            _buildTextField(
              controller: _passwordController,
              labelText: "Password",
              hintText: "Password",
              icon: Icons.key,
            ),
            SizedBox(height: 20),
            SizedBox(
              height: 45,
              width: double.infinity,
              child: ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all<Color>(
                    Colors.white,
                  ), // White bg
                  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.0),
                      side: const BorderSide(color: Colors.grey), // grey border
                    ),
                  ),
                ),
                onPressed: _saveAccount,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.google,
                      color: Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Sign in with Google",
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              height: 45,
              width: double.infinity,
              child: ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.all<Color>(
                    Color(0xFFE574BC),
                  ),
                  shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18.0),
                    ),
                  ),
                ),
                onPressed: _saveAccount,
                child: const Text(
                  "Save",
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class premiumScreen extends StatefulWidget {
  const premiumScreen({Key? key}) : super(key: key);

  @override
  State<premiumScreen> createState() => _premiumScreenState();
}

class _premiumScreenState extends State<premiumScreen> {
  Widget planCard({
    required String title,
    required double price,
    required int numOfUsers,
    required String subTitle,
    String? description1,
    String? description2,
    String? description3,
    String? description4,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(price: price, title: title),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white,
              Color(0xFFFFE5EC),
              Color(0xFFFFC2D1), // rose
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 8,
              offset: Offset(2, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                Spacer(),
                Text(
                  "\$$price / month",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Text(subTitle, style: TextStyle(color: Colors.grey[700])),
                const Spacer(),
                numOfUsers == 1
                    ? Text(
                        "$numOfUsers user / Month",
                        style: TextStyle(color: Colors.grey[700]),
                      )
                    : Text(
                        "$numOfUsers users / Month",
                        style: TextStyle(color: Colors.grey[700]),
                      ),
              ],
            ),
            SizedBox(height: 12),
            if (description1 != null) featureRow(description1),
            if (description2 != null) featureRow(description2),
            if (description3 != null) featureRow(description3),
            if (description4 != null) featureRow(description4),
          ],
        ),
      ),
    );
  }

  // helper widget
  Widget featureRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 20),
          SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // bottom sheet stays white
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          children: [
            planCard(
              title: "Individual Plan",
              price: 49,
              numOfUsers: 1,
              subTitle: "Crafted for single users",
              description1: "Ad - free experience",
              description2: "Offline mode",
              description3: "Exclusive content",
              description4: "Priority support",
            ),
            planCard(
              title: "Family Plan",
              price: 79,
              numOfUsers: 5,
              subTitle: "Crafted for a full family",
            ),
            planCard(
              title: "Student Plan",
              price: 29,
              numOfUsers: 2,
              subTitle: "Crafted for a educator",
            ),
          ],
        ),
      ),
    );
  }
}
