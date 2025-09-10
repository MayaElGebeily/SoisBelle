import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../providers/video_provider.dart';
import '../services/youtube_service.dart';
import 'VideoPlayerScreen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final supabase = Supabase.instance.client;
  List<String> favoritesVideoIds = [];
  final TextEditingController _searchController = TextEditingController();
  bool _clear = false;
  bool _showSearchBar = false;
  late stt.SpeechToText _speech;
  bool _isListening = false;

  bool _isPremium = false;

  /// Ads
  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;

  Future<bool> _checkPremium() async {
    final user = supabase.auth.currentUser;
    if (user == null) return false;

    final response = await supabase
        .from('users')
        .select('is_premium')
        .eq('id', user.id)
        .single();

    return response['is_premium'] ?? false;
  }
  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();

    _searchController.addListener(() {
      setState(() {
        _clear = _searchController.text.isNotEmpty;
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _isPremium = await _checkPremium();
      Provider.of<VideoProvider>(context, listen: false).fetchFeminineVideos(isPremium: _isPremium);
      if (!_isPremium) {
        _loadBannerAd();
        _loadInterstitialAd();
      }
      setState(() {});
    });
  }
  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: "ca-app-pub-3940256099942544/6300978111",
      size: AdSize.banner,
      request: const AdRequest(),
      listener: const BannerAdListener(),
    )..load();
  }
  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: "ca-app-pub-3940256099942544/1033173712",
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
        },
      ),
    );
  }
  void _showInterstitialAd() {
    if (_interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
      _loadInterstitialAd(); // Preload next
    }
  }
  void _stopSearch() {
    setState(() {
      _showSearchBar = false;
      _searchController.clear();
    });
  }
  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize(
        onStatus: (status) => print('Speech status: $status'),
        onError: (error) => print('Speech error: $error'),
      );

      if (!available) {
        if (kDebugMode) {
          print("Speech recognition not available");
        }
        return;
      }

      setState(() => _isListening = true);
      _speech.listen(
        onResult: (result) {
          setState(() {
            _searchController.text = result.recognizedWords;
          });
          if (result.finalResult && result.recognizedWords.trim().isNotEmpty) {
            Provider.of<VideoProvider>(context, listen: false)
                .searchVideos(result.recognizedWords.trim());
          }
        },
      );
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }
  Stream<String?> _getProfileImageUrl() {
    final user = supabase.auth.currentUser;
    if (user == null) return const Stream.empty();

    return supabase
        .from('users')
        .stream(primaryKey: ['id'])
        .eq('id', user.id)
        .map((rows) => rows.isNotEmpty ? rows.first['avatar_url'] as String? : null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color(0xFFE574BC),
          title: Container(
            height: 45,
            margin: const EdgeInsets.only(top: 10),
            child: _showSearchBar
                ? TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: _stopSearch,
                    ),
                    IconButton(
                      icon: Icon(Icons.mic,
                          color:
                          _isListening ? Colors.red : Colors.grey),
                      onPressed: _listen,
                    ),
                  ],
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                    vertical: 10, horizontal: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                  const BorderSide(color: Colors.black, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                  const BorderSide(color: Colors.black, width: 1),
                ),
              ),
              onSubmitted: (query) {
                if (query.trim().isNotEmpty) {
                  Provider.of<VideoProvider>(context, listen: false)
                      .searchVideos(query.trim());
                }
              },
            )
                : Row(
              children: [
                const CircleAvatar(
                  backgroundImage: AssetImage('assets/icons/2.png'),
                  radius: 20,
                ),
                const SizedBox(width: 10),
                const Text("Sois Belle",
                    style: TextStyle(color: Colors.white)),
                const Spacer(),
                IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none_outlined,
                        color: Colors.white)),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _showSearchBar = true;
                    });
                  },
                  icon: const Icon(Icons.search, color: Colors.white),
                ),
                StreamBuilder<String?>(
                  stream: _getProfileImageUrl(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const CircleAvatar(
                        backgroundColor: Colors.grey,
                        radius: 20,
                        child: Icon(Icons.person, color: Colors.white),
                      );
                    }

                    if (snapshot.hasData && snapshot.data != null) {
                      return CircleAvatar(
                        key: ValueKey(snapshot.data), // ✅ force rebuild when URL changes
                        backgroundImage: NetworkImage(snapshot.data!),
                        radius: 20,
                      );
                    }

                    return const CircleAvatar(
                      backgroundColor: Colors.grey,
                      radius: 20,
                      child: Icon(Icons.person, color: Colors.white),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      body: Consumer<VideoProvider>(
        builder: (context, videoProvider, child) {
          final videos = videoProvider.videos;
          if (videoProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (videoProvider.error != null) {
            return Center(child: Text(videoProvider.error!));
          }

          return ListView.builder(
            itemCount: videos.length + (_isPremium ? 0 : 1), // add banner
            itemBuilder: (BuildContext context, int index) {
              if (!_isPremium && index == videos.length) {
                // Banner Ad at bottom
                return _bannerAd == null
                    ? const SizedBox.shrink()
                    : Container(
                  alignment: Alignment.center,
                  width: _bannerAd!.size.width.toDouble(),
                  height: _bannerAd!.size.height.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                );
              }

              final video = videos[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                child: ListTile(
                  leading: Image.network(
                    video.url,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                  title: Text(video.title),
                  subtitle: Text(video.channelTitle),
                  trailing: IconButton(
                    icon: Icon(
                      video.localPath != null ? Icons.check_circle : Icons.download,
                      color: video.localPath != null ? Colors.green : Colors.grey,
                    ),
                    onPressed: () async {
                      if (video.localPath == null) {
                        final youtubeService = YoutubeService(); // ✅ Create instance
                        final localPath = await youtubeService.downloadVideo(
                          video.url,
                          video.id,
                        );
                        setState(() {
                          video.localPath = localPath; // mark as downloaded
                        });
                      }
                    },
                  ),
                  onTap: () {
                    if (!_isPremium) {
                      _showInterstitialAd(); // show ad before playing
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => VideoPlayerScreen(
                          videoId: video.id,
                          localPath: video.localPath,
                          isPremium: _isPremium,
                        ),
                      ),
                    );
                  },
                ),
              );

            },
          );
        },
      ),
    );
  }
}
