import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const InstaAudioApp());
}

class InstaAudioApp extends StatelessWidget {
  const InstaAudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Insta Audio Downloader',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE1306C),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _urlController = TextEditingController();
  bool _isLoading = false;
  String _status = '';
  String _audioUrl = '';
  String _thumbnailUrl = '';
  String _title = '';

  Future<void> _fetchAudio() async {
    final url = _urlController.text.trim();
    if (url.isEmpty || !url.contains('instagram.com')) {
      setState(() => _status = '❌ Valid Instagram URL daalo!');
      return;
    }

    setState(() {
      _isLoading = true;
      _status = '🔍 Fetching audio...';
      _audioUrl = '';
      _thumbnailUrl = '';
      _title = '';
    });

    try {
      // Instagram Reels Downloader API via RapidAPI
      final apiUrl = Uri.parse(
          'https://instagram-reels-downloader-api.p.rapidapi.com/download?url=${Uri.encodeComponent(url)}');

      final response = await http.get(apiUrl, headers: {
        'x-rapidapi-key': 'b59fde7063mshd5f6071b984ee2fp1e2352jsnf584d12bcaaf',
        'x-rapidapi-host': 'instagram-reels-downloader-api.p.rapidapi.com',
      }).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Handle response structure from this API
        final mediaList = data['media'] ?? [];
        String audioLink = '';
        String thumbLink = data['thumbnail'] ?? data['thumb'] ?? '';
        String titleText = data['title'] ?? data['caption'] ?? 'Instagram Reel Audio';

        // Try to find audio-only or lowest quality (audio) stream
        if (mediaList is List && mediaList.isNotEmpty) {
          for (var item in mediaList) {
            if (item['type'] == 'audio' || (item['url'] ?? '').contains('audio')) {
              audioLink = item['url'] ?? '';
              break;
            }
          }
          // Fallback: use first media URL
          if (audioLink.isEmpty) {
            audioLink = mediaList[0]['url'] ?? '';
          }
        } else {
          audioLink = data['url'] ?? data['download_url'] ?? '';
        }

        setState(() {
          _status = audioLink.isNotEmpty ? '✅ Audio Ready!' : '⚠️ Audio URL nahi mila';
          _audioUrl = audioLink;
          _thumbnailUrl = thumbLink;
          _title = titleText;
          _isLoading = false;
        });
      } else {
        setState(() {
          _status = '❌ Failed. Check your API key.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _status = '❌ Error: Check internet connection';
        _isLoading = false;
      });
    }
  }

  void _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) {
      _urlController.text = data!.text!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF405DE6),
              Color(0xFF5851DB),
              Color(0xFF833AB4),
              Color(0xFFC13584),
              Color(0xFFE1306C),
              Color(0xFFFD1D1D),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              // Logo & Title
              const Icon(Icons.music_note_rounded, size: 60, color: Colors.white),
              const SizedBox(height: 10),
              const Text(
                'Insta Audio Downloader',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Download audio from Instagram Reels',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 40),

              // Input Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white30),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      TextField(
                        controller: _urlController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Instagram Reel URL paste karo...',
                          hintStyle: const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: Colors.white.withOpacity(0.1),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.paste, color: Colors.white70),
                            onPressed: _pasteFromClipboard,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _fetchAudio,
                          icon: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.download_rounded),
                          label: Text(
                            _isLoading ? 'Processing...' : 'Get Audio',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE1306C),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Status & Result
              if (_status.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _status,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600),
                        ),
                        if (_audioUrl.isNotEmpty) ...[
                          const SizedBox(height: 15),
                          if (_thumbnailUrl.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                _thumbnailUrl,
                                height: 120,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const SizedBox(),
                              ),
                            ),
                          const SizedBox(height: 10),
                          Text(
                            _title,
                            style: const TextStyle(color: Colors.white70),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 15),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                await Clipboard.setData(
                                    ClipboardData(text: _audioUrl));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Audio URL copied!')),
                                );
                              },
                              icon: const Icon(Icons.copy),
                              label: const Text('Copy Audio URL'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFFE1306C),
                              ),
                            ),
                          ),
                        ]
                      ],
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
