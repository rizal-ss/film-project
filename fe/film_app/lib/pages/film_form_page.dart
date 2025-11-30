import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';

class FilmFormPage extends StatefulWidget {
  final Map<String, dynamic>? film;

  const FilmFormPage({super.key, this.film});

  @override
  State<FilmFormPage> createState() => _FilmFormPageState();
}

class _FilmFormPageState extends State<FilmFormPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController nameC = TextEditingController();
  final TextEditingController genreC = TextEditingController();
  final TextEditingController ratingC = TextEditingController();
  final TextEditingController descriptionC = TextEditingController();
  bool loading = false;

  final Color primaryColor = const Color(0xFF4ECDC4);
  final Color bgColor = Colors.grey[100]!;

  late AnimationController _buttonController;

  @override
  void initState() {
    super.initState();
    if (widget.film != null) {
      nameC.text = widget.film!['name'];
      genreC.text = widget.film!['genre'];
      ratingC.text = widget.film!['rating'].toString();
      descriptionC.text = widget.film!['description'];
    }

    _buttonController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
  }

  @override
  void dispose() {
    _buttonController.dispose();
    super.dispose();
  }

  Future<void> saveFilm() async {
    if (nameC.text.isEmpty || genreC.text.isEmpty || ratingC.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Nama, Genre, dan Rating wajib diisi")));
      return;
    }

    final double? rating = double.tryParse(ratingC.text);
    if (rating == null || rating < 0 || rating > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Rating harus 0–10")));
      return;
    }

    setState(() => loading = true);
    _buttonController.forward();

    final Map<String, dynamic> payload = {
      "name": nameC.text,
      "genre": genreC.text,
      "rating": rating,
      "description": descriptionC.text,
    };

    bool success = false;

    if (widget.film != null) {
      success = await ApiService.updateFilm(widget.film!['id'], payload);
    } else {
      success = await ApiService.addFilm(payload);
    }

    await Future.delayed(const Duration(milliseconds: 400)); // smooth anim

    _buttonController.reverse();
    setState(() => loading = false);

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Gagal menyimpan film")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.film != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Film" : "Tambah Film",
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            buildTextField("Nama Film", nameC),
            const SizedBox(height: 16),
            buildTextField("Genre", genreC),
            const SizedBox(height: 16),
            buildTextField("Rating (0–10)", ratingC,
                keyboard: TextInputType.number),
            const SizedBox(height: 16),
            buildTextField("Deskripsi", descriptionC, maxLines: 4),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: AnimatedBuilder(
                animation: _buttonController,
                builder: (context, child) {
                  double scale = 1 + _buttonController.value * 0.1;
                  return Transform.scale(
                    scale: scale,
                    child: ElevatedButton(
                      onPressed: loading ? null : saveFilm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: loading
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              isEdit ? "Update Film" : "Tambah Film",
                              style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white),
                            ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget buildTextField(String label, TextEditingController controller,
      {TextInputType keyboard = TextInputType.text, int maxLines = 1}) {
    return Focus(
      onFocusChange: (hasFocus) {
        setState(() {}); // rebuild untuk glow effect
      },
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        style: GoogleFonts.poppins(),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(),
          filled: true,
          fillColor: bgColor,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                  color: primaryColor.withOpacity(0.9), width: 2.2)),
        ),
      ),
    );
  }
}
