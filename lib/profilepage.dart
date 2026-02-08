import 'package:fitness_app/apis_page.dart';
import 'package:fitness_app/daywiseexercise.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

// Reusable exercise card widget
Widget exerciseCard({
  required String title,
  required String subtitle,
  required String youtubeId,
  required int workoutNumber,
  VoidCallback? onTap,
}) {
  // YouTube thumbnail URL
  final thumbUrl = 'https://img.youtube.com/vi/$youtubeId/0.jpg';

  return InkWell(
    onTap: onTap,
    child: Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SizedBox(
        height: 120,
        child: Row(
          children: [
            // Thumbnail with Play Button
            Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    bottomLeft: Radius.circular(12),
                  ),
                  child: Image.network(
                    thumbUrl,
                    width: 160,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 160,
                        height: double.infinity,
                        decoration: const BoxDecoration(
                          color: Colors.grey,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                        ),
                        child: const Icon(
                          Icons.video_library,
                          color: Colors.white,
                          size: 40,
                        ),
                      );
                    },
                  ),
                ),
                // Play Button Overlay
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(150),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),

            // Title + subtitle + Workout Number
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Workout $workoutNumber',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    ),
  );
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<List<Routine>> _futureRoutines;

  @override
  void initState() {
    super.initState();
    _futureRoutines = ApisPage.fetchRoutines();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Routine>>(
        future: _futureRoutines,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final routines = snapshot.data ?? [];

          if (routines.isEmpty) {
            return const Center(child: Text('No exercise routines available.'));
          }

          // Here routines might be [Beginner, Intermediate, Advanced, ...]
          return DefaultTabController(
            length: routines.length,
            child: Column(
              children: [
                TabBar(
                  isScrollable: true,
                  tabs: routines
                      .map(
                        (r) => Tab(
                          text: r
                              .exerciseName, // Beginner / Intermediate / Advanced
                        ),
                      )
                      .toList(),
                ),
                Expanded(
                  child: TabBarView(
                    children: routines.map((routine) {
                      return _RoutineDetail(routine: routine);
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RoutineDetail extends StatefulWidget {
  final Routine routine;

  const _RoutineDetail({required this.routine});

  @override
  State<_RoutineDetail> createState() => _RoutineDetailState();
}

class _RoutineDetailState extends State<_RoutineDetail> {
  late String _selectedDay;

  final days = <String, List<DayExercise>>{};

  @override
  void initState() {
    super.initState();
    days.addAll({
      'Sunday': widget.routine.sunday,
      'Monday': widget.routine.monday,
      'Tuesday': widget.routine.tuesday,
      'Wednesday': widget.routine.wednesday,
      'Thursday': widget.routine.thursday,
      'Friday': widget.routine.friday,
      'Saturday': widget.routine.saturday,
    });

    // Set initial selected day to first day with workouts
    _selectedDay = days.entries
        .firstWhere(
          (entry) => entry.value.isNotEmpty,
          orElse: () => MapEntry('Sunday', []),
        )
        .key;
  }

  @override
  Widget build(BuildContext context) {
    final selectedExercises = days[_selectedDay] ?? [];

    return Column(
      children: [
        // Level and Trainer info
        Container(
          color: Colors.grey.shade100,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Level: ${widget.routine.exerciseName}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text('Trainer ID: ${widget.routine.trainerId}'),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Horizontal Day Selector
        SizedBox(
          height: 70,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: days.length,
            itemBuilder: (context, index) {
              final dayEntry = days.entries.elementAt(index);
              final dayName = dayEntry.key;
              final hasWorkout = dayEntry.value.isNotEmpty;

              return GestureDetector(
                onTap: () {
                  setState(() => _selectedDay = dayName);
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _selectedDay == dayName
                        ? Colors.blue
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _selectedDay == dayName
                          ? Colors.blue
                          : Colors.grey.shade300,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        dayName.substring(0, 3), // Sun, Mon, Tue, etc.
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: _selectedDay == dayName
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (hasWorkout)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _selectedDay == dayName
                                ? Colors.white
                                : Colors.green,
                            shape: BoxShape.circle,
                          ),
                        )
                      else
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade400,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Workout Details for Selected Day
        Expanded(
          child: selectedExercises.isEmpty
              ? Center(
                  child: Text(
                    'No workouts for $_selectedDay',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        '${selectedExercises.length} workout${selectedExercises.length > 1 ? 's' : ''} for $_selectedDay',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...selectedExercises.asMap().entries.map((entry) {
                      final index = entry.key + 1;
                      final ex = entry.value;

                      return exerciseCard(
                        title: ex.description,
                        subtitle: 'Video ID: ${ex.link}',
                        youtubeId: ex.link,
                        workoutNumber: index,
                        onTap: () async {
                          // Use WebView for both Android/iOS and Web
                          if (kIsWeb) {
                            // For web, use the YouTube URL directly (opens in-app)
                            final embedUrl =
                                'https://www.youtube.com/embed/${ex.link}?autoplay=1&rel=0&modestbranding=1';

                            final controller = WebViewController()
                              ..setJavaScriptMode(JavaScriptMode.unrestricted)
                              ..setBackgroundColor(const Color(0x00000000))
                              ..loadRequest(Uri.parse(embedUrl));

                            await showDialog<void>(
                              context: context,
                              builder: (ctx) {
                                return Dialog(
                                  insetPadding: const EdgeInsets.all(16),
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 480,
                                    child: Column(
                                      children: [
                                        AppBar(
                                          automaticallyImplyLeading: false,
                                          title: Text('Workout $index'),
                                          actions: [
                                            IconButton(
                                              icon: const Icon(Icons.close),
                                              onPressed: () =>
                                                  Navigator.of(ctx).pop(),
                                            ),
                                          ],
                                        ),
                                        Expanded(
                                          child: WebViewWidget(
                                            controller: controller,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          } else if (Platform.isAndroid || Platform.isIOS) {
                            // For Android/iOS use the native YouTube player for reliable playback
                            final ytController = YoutubePlayerController(
                              initialVideoId: ex.link,
                              flags: const YoutubePlayerFlags(
                                autoPlay: true,
                                mute: false,
                              ),
                            );

                            await showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              builder: (ctx) => FractionallySizedBox(
                                heightFactor: 0.6,
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                  child: Scaffold(
                                    appBar: AppBar(
                                      title: Text('Workout $index'),
                                      automaticallyImplyLeading: false,
                                      actions: [
                                        IconButton(
                                          icon: const Icon(Icons.close),
                                          onPressed: () =>
                                              Navigator.of(ctx).pop(),
                                        ),
                                      ],
                                    ),
                                    body: YoutubePlayer(
                                      controller: ytController,
                                      showVideoProgressIndicator: true,
                                      progressIndicatorColor: Colors.redAccent,
                                    ),
                                  ),
                                ),
                              ),
                            );

                            // Dispose controller after modal is closed
                            try {
                              ytController.pause();
                              ytController.dispose();
                            } catch (_) {}
                          } else {
                            // Fallback: open externally
                            final uri = Uri.parse(
                              'https://www.youtube.com/watch?v=${ex.link}',
                            );
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          }
                        },
                      );
                    }),
                  ],
                ),
        ),
      ],
    );
  }
}
