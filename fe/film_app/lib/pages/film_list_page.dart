import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import 'film_form_page.dart';

class FilmListPage extends StatefulWidget {
  const FilmListPage({super.key});

  @override
  State<FilmListPage> createState() => _FilmListPageState();
}

class _FilmListPageState extends State<FilmListPage>
    with SingleTickerProviderStateMixin {
  late Future<List<dynamic>> films;

  final Color primaryColor = const Color(0xFF4ECDC4);
  final Color primaryDark = const Color(0xFF357C76);
  final Color accentColor = const Color(0xFFFF6B6B);
  final Color cardColor = Colors.white;

  late AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    films = ApiService.getFilms();

    // FAB animation controller
    _fabController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 100));
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  void refreshData() {
    setState(() {
      films = ApiService.getFilms();
    });
  }

  // Fungsi untuk pilih icon sesuai genre
  IconData getGenreIcon(String genre) {
    switch (genre.toLowerCase()) {
      case 'action':
        return Icons.local_fire_department;
      case 'drama':
        return Icons.theater_comedy;
      case 'comedy':
        return Icons.sentiment_satisfied;
      case 'horror':
        return Icons.nightlight_round;
      case 'romance':
        return Icons.favorite;
      default:
        return Icons.movie;
    }
  }

  // Fungsi untuk warna badge genre
  Color getGenreColor(String genre) {
    switch (genre.toLowerCase()) {
      case 'action':
        return Colors.redAccent;
      case 'drama':
        return Colors.deepPurpleAccent;
      case 'comedy':
        return Colors.orangeAccent;
      case 'horror':
        return Colors.black54;
      case 'romance':
        return Colors.pinkAccent;
      default:
        return primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Daftar Film", style: GoogleFonts.poppins()),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async => refreshData(),
        color: primaryColor,
        child: FutureBuilder<List<dynamic>>(
          future: films,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text("Terjadi kesalahan"));
            }

            final data = snapshot.data ?? [];
            if (data.isEmpty) {
              return const Center(child: Text("Belum ada film"));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: data.length,
              itemBuilder: (context, index) {
                final film = data[index];
                final genre = film['genre'] ?? '-';
                final genreColor = getGenreColor(genre);

                return Card(
                  color: cardColor,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  shadowColor: primaryColor.withOpacity(0.2),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                film['name'] ?? "Tanpa Judul",
                                style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: primaryDark),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  // Genre badge dengan animasi pop
                                  TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0.0, end: 1.0),
                                    duration: const Duration(milliseconds: 400),
                                    curve: Curves.elasticOut,
                                    builder: (context, value, child) {
                                      return Transform.scale(
                                        scale: value,
                                        child: child,
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: genreColor.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(30),
                                        boxShadow: [
                                          BoxShadow(
                                            color: genreColor.withOpacity(0.2),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          )
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            getGenreIcon(genre),
                                            size: 16,
                                            color: genreColor,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            genre,
                                            style: GoogleFonts.poppins(
                                                fontWeight: FontWeight.w600,
                                                color: genreColor),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Rating badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: accentColor, width: 1.5),
                                    ),
                                    child: Text(
                                      "⭐ ${film['rating'] ?? '-'}",
                                      style: GoogleFonts.poppins(
                                          color: accentColor,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                film['description'] ?? '-',
                                style: GoogleFonts.poppins(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit, color: primaryColor),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          FilmFormPage(film: film)),
                                );
                                if (result == true) refreshData();
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: accentColor),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text("Hapus Film"),
                                    content: const Text(
                                        "Apakah kamu yakin ingin menghapus film ini?"),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text("Batal"),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text("Hapus"),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  final success =
                                      await ApiService.deleteFilm(film['id']);
                                  if (success) refreshData();
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: GestureDetector(
        onTapDown: (_) => _fabController.forward(),
        onTapUp: (_) => _fabController.reverse(),
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.0, end: 1.1).animate(
            CurvedAnimation(parent: _fabController, curve: Curves.easeInOut),
          ),
          child: FloatingActionButton(
            backgroundColor: primaryColor,
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FilmFormPage()),
              );
              if (result == true) refreshData();
            },
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}
