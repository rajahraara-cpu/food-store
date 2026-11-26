import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_foodstore/bloc/profile/profile_bloc.dart';
import 'package:flutter_foodstore/core/constants/app_config.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  File? _image;
  final _picker = ImagePicker();
  Map<String, String> _errorMessages = {};
  String? _avatarUrl;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _getImage() async {
    // File dari dart:io tidak didukung di web
    if (kIsWeb) {
      ScaffoldMessenger.of(context).showSnackBar(
        _buildSnackbar(
          'Ganti foto belum didukung di web. Jalankan di Android/Windows.',
          Colors.orange,
        ),
      );
      return;
    }
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (!mounted) return;
      if (pickedFile != null) {
        setState(() => _image = File(pickedFile.path));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          _buildSnackbar('No Image Selected', Colors.red),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        _buildSnackbar('Gagal memilih gambar', Colors.red),
      );
    }
  }

  // Ubah response error Laravel (422) jadi Map<field, pesan>
  Map<String, String> _parseErrors(Map<String, dynamic> error) {
    final result = <String, String>{};
    final errors = error['errors'];
    if (errors is Map) {
      errors.forEach((key, value) {
        if (value is List && value.isNotEmpty) {
          result[key.toString()] = value.first.toString();
        } else if (value != null) {
          result[key.toString()] = value.toString();
        }
      });
    }
    if (result.isEmpty && error['message'] != null) {
      result['message'] = error['message'].toString();
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return _buildProfileSection();
  }

  Widget _buildProfileSection() {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          state.maybeWhen(
            loadedProfile: (customer) {
              setState(() {
                _fullNameController.text = customer.name ?? '';
                _emailController.text = customer.email ?? '';
                _avatarUrl = customer.image == null
                    ? null
                    : '${AppConfig.STORAGE_AVATAR}${customer.image}';
                _errorMessages = {};
              });
            },
            updatedProfile: (message) {
              ScaffoldMessenger.of(context).showSnackBar(
                _buildSnackbar(message, Colors.green),
              );
              _passwordController.clear();
              _confirmPasswordController.clear();
              context.read<ProfileBloc>().add(const ProfileEvent.loadProfile());
            },
            failure: (error) {
              final parsed = _parseErrors(error);
              setState(() => _errorMessages = parsed);
              if (parsed.containsKey('message')) {
                ScaffoldMessenger.of(context).showSnackBar(
                  _buildSnackbar(parsed['message']!, Colors.red),
                );
              }
            },
            error: (message) {
              ScaffoldMessenger.of(context).showSnackBar(
                _buildSnackbar(message, Colors.red),
              );
            },
            orElse: () {},
          );
        },
        builder: (context, state) {
          ImageProvider? avatar;
          if (_image != null) {
            avatar = FileImage(_image!);
          } else if (_avatarUrl != null) {
            avatar = NetworkImage(_avatarUrl!);
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          spacing: 20,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Center(
                              child: Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 50,
                                    backgroundImage: avatar,
                                    backgroundColor: Colors.grey,
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: _getImage,
                                      child: const CircleAvatar(
                                        radius: 18,
                                        backgroundColor: Colors.deepOrange,
                                        child: Icon(
                                          Icons.camera_alt,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _textFieldFullName(),
                            _textFieldEmail(),
                            _textFieldPassword(),
                            _textFieldConfirmPassword(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: _buttonUpdateProfile(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _textFieldFullName() {
    return TextFormField(
      controller: _fullNameController,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: 'Full Name',
        hintText: 'Enter your full name',
        errorText: _errorMessages['name'],
        prefixIcon: const Icon(Icons.person),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your full name';
        }
        return null;
      },
    );
  }

  Widget _textFieldEmail() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
        labelText: 'Email',
        hintText: 'Enter your email',
        errorText: _errorMessages['email'],
        prefixIcon: const Icon(Icons.email),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter your email';
        }
        if (!RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
          return 'Please enter a valid email';
        }
        return null;
      },
    );
  }

  Widget _textFieldPassword() {
    return TextFormField(
      controller: _passwordController,
      obscureText: true,
      decoration: InputDecoration(
        labelText: 'Password',
        hintText: 'Enter your password',
        errorText: _errorMessages['password'],
        prefixIcon: const Icon(Icons.lock),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
    );
  }

  Widget _textFieldConfirmPassword() {
    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: true,
      decoration: InputDecoration(
        labelText: 'Confirm Password',
        hintText: 'Re-enter your password',
        errorText: _errorMessages['password_confirmation'],
        prefixIcon: const Icon(Icons.lock_outline),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      validator: (value) {
        if (_passwordController.text.isNotEmpty &&
            value != _passwordController.text) {
          return 'Passwords do not match';
        }
        return null;
      },
    );
  }

  Widget _buttonUpdateProfile() {
    return FilledButton(
      onPressed: () {
        if (_formKey.currentState!.validate()) {
          final password = _passwordController.text;
          final confirmPassword = _confirmPasswordController.text;

          context.read<ProfileBloc>().add(
                ProfileEvent.updateProfile(
                  name: _fullNameController.text,
                  email: _emailController.text,
                  image: _image,
                  // Kosong = tidak ganti password
                  password: password.isEmpty ? null : password,
                  passwordConfirmation:
                      confirmPassword.isEmpty ? null : confirmPassword,
                ),
              );
        }
      },
      style: FilledButton.styleFrom(
        backgroundColor: Colors.orange,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: const Center(
        child: Text(
          'Update Profile',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
    );
  }

  SnackBar _buildSnackbar(String message, Color color) {
    return SnackBar(
      content: Text(message),
      backgroundColor: color,
      showCloseIcon: true,
    );
  }
}