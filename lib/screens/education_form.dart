import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _school = '';
  String _level = 'SMA';
  String _year = '';
  String _imageUrl = '';

  bool _isSubmitting = false;

  // Pilihan jenjang pendidikan.
  final List<String> _levels = [
    'SD',
    'SMP',
    'SMA/SMK',
    'D3',
    'D4',
    'S1',
    'S2',
    'S3',
    'Lainnya',
  ];

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Check authentication before submitting.
    final allowed = await ensureLoggedIn(context);

    if (!mounted || !allowed) return;

    final token = context.read<AuthState>().token;

    if (token == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please login first.')));
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final education = Education(
        school: _school.trim(),
        level: _level,
        year: int.parse(_year.trim()),
        educationImageUrl: _imageUrl.trim(),
      );

      final result = await context.read<ApiClient>().createEducation(
        education,
        token: token,
      );

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Education Saved!'),
            content: Text('${result.school} has been added successfully.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );

      if (!mounted) return;

      // Return true so the previous screen can refresh its list.
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        // Token may have been revoked.
        try {
          await context.read<AuthState>().logout();
        } catch (_) {
          // AuthState clears the local token in finally.
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your session has expired. Please login again.'),
          ),
        );

        await ensureLoggedIn(context);
      } else {
        String message;

        if (error.statusCode == 403) {
          message = 'You do not have permission to add Education.';
        } else if (error.statusCode == 400) {
          message = 'Invalid Education data. Please check your input.';
        } else {
          message = 'Failed to save Education. Error: ${error.statusCode}';
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('An error occurred: $error')));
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
      appBar: AppBar(title: const Text('Add Education')),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'School / Institution',
                  hintText: 'Example: SMA Negeri 1',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  _school = value;
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'School name cannot be empty!';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _level,
                decoration: const InputDecoration(
                  labelText: 'Education Level',
                  border: OutlineInputBorder(),
                ),
                items: _levels.map((level) {
                  return DropdownMenuItem(value: level, child: Text(level));
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _level = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Year',
                  hintText: 'Example: 2023',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  _year = value;
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Year cannot be empty!';
                  }

                  final year = int.tryParse(value.trim());

                  if (year == null || value.trim().length != 4 || year < 1900) {
                    return 'Enter a valid 4-digit year!';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Education Image URL (Optional)',
                  hintText: 'https://example.com/image.jpg',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  _imageUrl = value;
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return null;
                  }

                  final uri = Uri.tryParse(value.trim());

                  if (uri == null ||
                      !uri.hasScheme ||
                      !['http', 'https'].contains(uri.scheme) ||
                      uri.host.isEmpty) {
                    return 'Enter a valid HTTP or HTTPS URL!';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const CircularProgressIndicator()
                      : const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
