// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _institution = "";
  String _level = "S1";
  String _major = "";
  String _startYear = "";
  String _endYear = "";
  String _kesan = "";
  String _thumbnail = "";
  bool _isSubmitting = false;

  final List<String> _levels = ['SMA/SMK', 'D3', 'S1', 'S2', 'S3'];

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    // Pastikan sudah login; kalau belum, arahkan ke LoginScreen.
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();
    final messenger = ScaffoldMessenger.of(context);
    final token = auth.token;
    if (token == null) return;

    setState(() {
      _isSubmitting = true;
    });

    // Model Django `Education` hanya punya title, description, kesan, dan
    // thumbnail. Jadi nama institusi -> title, sedangkan jenjang, jurusan,
    // dan tahun digabung ke description (sesuai komentar di models.py).
    final newEducation = Education(
      title: _institution.trim(),
      description:
          '$_level - ${_major.trim()} (${_startYear.trim()} - ${_endYear.trim()})',
      kesan: _kesan.trim().isEmpty ? null : _kesan.trim(),
      thumbnail: _thumbnail.trim().isEmpty ? null : _thumbnail.trim(),
    );

    try {
      final created = await api.createEducation(newEducation, token: token);
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Pendidikan berhasil ditambahkan!'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('ID: ${created.id ?? '-'}'),
                  Text('Institusi: ${created.title}'),
                  Text('Detail: ${created.description}'),
                  if (created.kesan != null && created.kesan!.isNotEmpty)
                    Text('Kesan: ${created.kesan}'),
                  if (created.thumbnail != null &&
                      created.thumbnail!.isNotEmpty)
                    Text('Thumbnail: ${created.thumbnail}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;
      // Halaman ini bisa dibuka lewat push (kartu Home) atau pushReplacement
      // (drawer), jadi kosongkan stack dan kembali ke Home agar konsisten.
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => MyHomePage()),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // Token tidak valid/kedaluwarsa: logout lalu minta login ulang.
        await auth.logout();
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Sesi berakhir. Silakan login kembali.'),
          ),
        );
        await ensureLoggedIn(context);
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan pendidikan (${e.statusCode})'),
          ),
        );
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Education Form')),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // === Institution ===
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    enabled: !_isSubmitting,
                    decoration: InputDecoration(
                      hintText: "Contoh: Universitas Indonesia",
                      labelText: "Nama Institusi",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                    onChanged: (String? value) {
                      _institution = value ?? '';
                    },
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Nama institusi tidak boleh kosong!";
                      }
                      if (value.trim().length < 3) {
                        return "Nama institusi minimal 3 karakter!";
                      }
                      if (value.trim().length > 100) {
                        return "Nama institusi maksimal 100 karakter!";
                      }
                      return null;
                    },
                  ),
                ),

                // === Level ===
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: "Jenjang",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                    initialValue: _level,
                    items: _levels
                        .map(
                          (level) => DropdownMenuItem(
                            value: level,
                            child: Text(level),
                          ),
                        )
                        .toList(),
                    onChanged: _isSubmitting
                        ? null
                        : (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _level = newValue;
                              });
                            }
                          },
                  ),
                ),

                // === Major ===
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    enabled: !_isSubmitting,
                    decoration: InputDecoration(
                      hintText: "Contoh: Ilmu Komputer",
                      labelText: "Jurusan",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                    onChanged: (String? value) {
                      _major = value ?? '';
                    },
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Jurusan tidak boleh kosong!";
                      }
                      if (value.trim().length > 100) {
                        return "Jurusan maksimal 100 karakter!";
                      }
                      return null;
                    },
                  ),
                ),

                // === Start Year ===
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    enabled: !_isSubmitting,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Contoh: 2025",
                      labelText: "Tahun Masuk",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                    onChanged: (String? value) {
                      _startYear = value ?? '';
                    },
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Tahun masuk tidak boleh kosong!";
                      }
                      final year = int.tryParse(value.trim());
                      if (year == null) {
                        return "Tahun masuk harus berupa angka!";
                      }
                      if (year < 1950 || year > 2100) {
                        return "Tahun masuk harus antara 1950 dan 2100!";
                      }
                      return null;
                    },
                  ),
                ),

                // === End Year ===
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    enabled: !_isSubmitting,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "Contoh: 2029",
                      labelText: "Tahun Lulus",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                    onChanged: (String? value) {
                      _endYear = value ?? '';
                    },
                    validator: (String? value) {
                      if (value == null || value.trim().isEmpty) {
                        return "Tahun lulus tidak boleh kosong!";
                      }
                      final end = int.tryParse(value.trim());
                      if (end == null) {
                        return "Tahun lulus harus berupa angka!";
                      }
                      if (end < 1950 || end > 2100) {
                        return "Tahun lulus harus antara 1950 dan 2100!";
                      }
                      final start = int.tryParse(_startYear.trim());
                      if (start != null && end < start) {
                        return "Tahun lulus tidak boleh sebelum tahun masuk!";
                      }
                      return null;
                    },
                  ),
                ),

                // === Kesan (Optional) ===
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    enabled: !_isSubmitting,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "Kesan selama berkuliah (opsional)",
                      labelText: "Kesan (Optional)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                    onChanged: (String? value) {
                      _kesan = value ?? '';
                    },
                  ),
                ),

                // === Thumbnail URL (Optional) ===
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    enabled: !_isSubmitting,
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      hintText: "https://example.com/logo.png (opsional)",
                      labelText: "URL Thumbnail (Optional)",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                    onChanged: (String? value) {
                      _thumbnail = value ?? '';
                    },
                    validator: (String? value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return null;
                      final uri = Uri.tryParse(text);
                      final valid =
                          uri != null &&
                          uri.host.isNotEmpty &&
                          (uri.scheme == 'http' || uri.scheme == 'https');
                      return valid
                          ? null
                          : 'Masukkan URL yang valid (http/https)';
                    },
                  ),
                ),

                // === Tombol Simpan ===
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(Colors.indigo),
                      ),
                      onPressed: _isSubmitting ? null : _submitForm,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              "Save",
                              style: TextStyle(color: Colors.white),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
