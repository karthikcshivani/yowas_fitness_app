// dart:convert not needed here; network calls moved to `ApisPage`

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:fitness_app/profilepage.dart';
import 'package:fitness_app/settingspage.dart';
import 'package:flutter/material.dart';
import 'package:fitness_app/fullscreenpage.dart';
import 'package:fitness_app/all_categories_page.dart';
import 'package:fitness_app/apis_page.dart';
import 'package:shimmer/shimmer.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List imageList = [];
  List categories = [];
  bool isLoading = true;
  bool isCategoriesLoading = true;
  int currentIndex = 0;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadApisData();
  }

  Future<void> _loadApisData() async {
    // Load images
    try {
      final imgs = await ApisPage.fetchImages();
      if (mounted) {
        setState(() {
          imageList = imgs;
          isLoading = false;
          errorMessage = null;
        });
      }
    } catch (e) {
      debugPrint('Exception occurred while fetching images: $e');
      if (mounted) {
        setState(() {
          isLoading = false;
          errorMessage = 'Error: $e';
        });
      }
    }

    // Load categories
    // try {
    //   final cats = await ApisPage.fetchCategories();
    //   if (mounted) {
    //     setState(() {
    //       categories = cats;
    //       isCategoriesLoading = false;
    //     });
    //   }
    // } catch (e) {
    //   debugPrint('Categories exception: $e');
    //   if (mounted) setState(() => isCategoriesLoading = false);
    // }
  }

  // Note: image & category fetch logic moved to `ApisPage`.

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                "Menu",
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Profile"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SettingsPage()),
                );
              },
            ),
          ],
        ),
      ),

      // ✅ BODY
      body: isLoading
          ? shimmerLoader()
          : errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        isLoading = true;
                        errorMessage = null;
                      });
                      _loadApisData();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : ListView(
              children: [
                const SizedBox(height: 20),

                // ✅ IMAGE SLIDER
                SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: imageList.isNotEmpty
                      ? CarouselSlider.builder(
                          itemCount: imageList.length,
                          itemBuilder: (context, index, realIndex) {
                            final item = imageList[index];
                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => FullScreenImage(
                                      imageUrl: item["download_url"],
                                      title: item["author"] ?? "Image",
                                    ),
                                  ),
                                );
                              },
                              child: Card(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                elevation: 6,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      CachedNetworkImage(
                                        imageUrl: item["download_url"],
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) =>
                                            const Center(
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                        errorWidget: (context, url, error) =>
                                            const Icon(Icons.error),
                                      ),
                                      Container(
                                        alignment: Alignment.bottomCenter,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withOpacity(0.7),
                                            ],
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          item["author"] ?? "Photo",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                          options: CarouselOptions(
                            height: 200,
                            autoPlay: true,
                            enlargeCenterPage: true,
                            viewportFraction: 0.85,
                            autoPlayInterval: const Duration(seconds: 3),
                            autoPlayAnimationDuration: const Duration(
                              milliseconds: 800,
                            ),
                            onPageChanged: (index, reason) {
                              setState(() => currentIndex = index);
                            },
                          ),
                        )
                      : const Center(child: Text("No images found")),
                ),

                const SizedBox(height: 15),

                // ✅ DOT INDICATOR
                if (imageList.isNotEmpty)
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(imageList.length, (index) {
                        return Container(
                          width: currentIndex == index ? 12 : 8,
                          height: currentIndex == index ? 12 : 8,
                          margin: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: currentIndex == index
                                ? Colors.blue
                                : Colors.grey.shade400,
                          ),
                        );
                      }),
                    ),
                  ),

                const SizedBox(height: 16),

                // ✅ CATEGORIES HEADER
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Categories',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // Navigate to the full categories page
                          if (categories.isNotEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AllCategoriesPage(items: categories),
                              ),
                            );
                          }
                        },
                        child: const Text('See all'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // ✅ CATEGORIES GRID
                if (isCategoriesLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: categories.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        final imageUrl =
                            cat['image'] ??
                            cat['thumbnailUrl'] ??
                            cat['url'] ??
                            '';
                        final title =
                            (cat['title'] ?? cat['name'] ?? 'Category')
                                .toString();
                        final shortTitle = title.split(' ').take(2).join(' ');

                        return Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: imageUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                        color: Colors.grey.shade200,
                                        child: const Icon(Icons.error),
                                      ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              shortTitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 20),

                const Center(
                  child: Text(
                    "Tap image to view full screen",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
    );
  }

  // ✅ SHIMMER LOADER
  Widget shimmerLoader() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        margin: const EdgeInsets.all(16),
        height: 220,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
