import 'package:flutter/material.dart';
import 'package:chewie/chewie.dart';
import 'package:video_player/video_player.dart';

class TrainingV extends StatelessWidget {
  final List<Map<String, String>> trainingVideos = const [
    {
      "title": "ادوات الوقايه الشخصيه",
      "desc": "اهم الادوات للوقايه الشخصيه",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260502-WA0022.mp4",
    },
    {
      "title": "ادوات الوقايه الشخصيه2",
      "desc": "اهم الادوات للوقايه الشخصيه",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260502-WA0023.mp4",
    },
    {
      "title": " Factory Safety Protocols",
      "desc": "",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260502-WA0024.mp4",
    },
    /* {
      "title": " اسباب الحريق",
      "desc": "  اسباب التي تؤدي للحرائق",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260502-WA0025.mp4",
    },*/
    {
      "title": " المواد الكيماوية",
      "desc": "طرق للتفادي المشاكل الكيماوية",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260502-WA0026.mp4",
    },
    {
      "title": "General Hazards ",
      "desc":
          "An overview of common risks and safety precautions in the factory",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260502-WA0027.mp4",
    },
    {
      "title": "المخاطر العامه ",
      "desc": "نظرة عامة على المخاطر الشائعة واحتياطات السلامة داخل المصنع.",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260502-WA0028.mp4",
    },
    /* {
      "title": "إرشادات السلامة",
      "desc": "كيفية التعامل مع المواد الكيميائية والأسمدة بأمان.",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260502-WA0029.mp4",
    },*/
    {
      "title": " اسباب الحريق",
      "desc": "اسباب التي تؤدي للحرائق.",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260502-WA0030.mp4",
    },
    {
      "title": " اإرشادات السلامة المهنيه",
      "desc": "  .",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260503-WA0030.mp4",
    },
    {
      "title": "معلومات عامه ",
      "desc": "معلومات عن اهميه الصحه النفسيه و الجسديه فالمصنع.",
      "url":
          "https://nswanmpgssxxwmtghrws.supabase.co/storage/v1/object/public/training-videos/VID-20260503-WA0031.mp4",
    },
    // ضيف باقي الـ 12 فيديو هنا
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        title: Image.asset("images/fertinova3.png", width: 40),
        centerTitle: true,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // الخلفية
          Container(color: Theme.of(context).scaffoldBackgroundColor),

          // النباتات الديكورية (Positioned)
          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          // استخدام CustomScrollView بدل SingleChildScrollView لحل مشكلة الـ Size
          CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(
                child: SizedBox(height: 20), // مسافة بسيطة بدل الـ 400
              ),
              SliverPadding(
                padding: const EdgeInsets.all(15),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      color: isDark
                          ? Theme.of(context).cardColor
                          : Colors.white,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.play_circle_fill,
                            color: Theme.of(context).primaryColor,
                            size: 35,
                          ),
                        ),
                        title: Text(
                          trainingVideos[index]['title']!,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF35424A),
                          ),
                        ),
                        subtitle: Text(
                          trainingVideos[index]['desc']!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.grey,
                          ),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => VideoPlayerScreen(
                                videoUrl: trainingVideos[index]['url']!,
                                videoTitle: trainingVideos[index]['title']!,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  }, childCount: trainingVideos.length),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// صفحة المشغل مع معالجة أخطاء الرندر
class VideoPlayerScreen extends StatefulWidget {
  final String videoUrl;
  final String videoTitle;

  const VideoPlayerScreen({
    super.key,
    required this.videoUrl,
    required this.videoTitle,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );

      await _videoPlayerController.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: true,
        looping: false,
        // تأكيد وجود الـ AspectRatio يمنع الـ RenderBox error
        aspectRatio: _videoPlayerController.value.aspectRatio,
        placeholder: Container(color: Colors.black),
        materialProgressColors: ChewieProgressColors(
          playedColor: Theme.of(context).primaryColor,
          handleColor: Theme.of(context).primaryColor,
          backgroundColor: Colors.grey,
        ),
      );
      setState(() {});
    } catch (e) {
      setState(() {
        _hasError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(widget.videoTitle),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: Center(
        child: _hasError
            ? const Text(
                "خطأ في تحميل الفيديو",
                style: TextStyle(color: Colors.white),
              )
            : _chewieController != null &&
                  _chewieController!.videoPlayerController.value.isInitialized
            ? AspectRatio(
                aspectRatio: _videoPlayerController.value.aspectRatio,
                child: Chewie(controller: _chewieController!),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text(
                    "جاري تهيئة المشغل...",
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
      ),
    );
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }
}
