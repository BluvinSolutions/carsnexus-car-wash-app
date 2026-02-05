import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:voyzo/Constants/keys_values.dart';
import 'package:voyzo/Constants/preference_utility.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/gradient_app_bar.dart';

import 'providers/support_tickets_provider.dart';

class RaiseNewTicketScreen extends StatefulWidget {
  const RaiseNewTicketScreen({super.key});

  @override
  State<RaiseNewTicketScreen> createState() => _RaiseNewTicketScreenState();
}

class _RaiseNewTicketScreenState extends State<RaiseNewTicketScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _subjectController;
  late TextEditingController _messageController;

  String? _selectedDepartment;
  String? _selectedService;
  String? _selectedPriority;

  final List<String> departments = [
    'Billing',
    'Technical Support',
    'General Inquiry',
    'Complaint',
    'Suggestion',
  ];

  final List<String> services = [
    'Car Wash',
    'Detailing',
    'Interior Cleaning',
    'Paint Protection',
    'Other',
  ];

  final List<String> priorities = ['Low', 'Medium', 'High'];

  bool _submitting = false;
  List<File> selectedFiles = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _subjectController = TextEditingController();
    _messageController = TextEditingController();
    _selectedPriority = 'Low';

    _nameController.text = SharedPreferenceUtil.getString(PrefKey.fullName);
    _emailController.text = SharedPreferenceUtil.getString(PrefKey.email);
    _phoneController.text = SharedPreferenceUtil.getString(PrefKey.mobile);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  int _priorityToInt(String? prio) {
    switch (prio) {
      case 'High':
        return 3;
      case 'Medium':
        return 2;
      case 'Low':
      default:
        return 1;
    }
  }

  // TODO: replace with real mapping from backend (department list API)
  int _departmentToId(String? dept) {
    if (dept == null) return 1;
    final index = departments.indexOf(dept);
    return (index >= 0 ? index + 1 : 1); // placeholder mapping
  }

  // TODO: replace with real mapping from backend (request_categories API)
  int _serviceToId(String? service) {
    if (service == null) return 1;
    final index = services.indexOf(service);
    return (index >= 0 ? index + 1 : 1); // placeholder mapping
  }

  /// Validates file size and type. Returns error message or null if valid.
  String? _validateFile(File file) {
    const maxSizeBytes = 2 * 1024 * 1024; // 2MB
    const allowedExtensions = ['.jpg', '.jpeg', '.png', '.pdf'];

    final fileSizeBytes = file.lengthSync();
    if (fileSizeBytes > maxSizeBytes) {
      return 'File exceeds 2MB limit';
    }

    final fileName = file.path.toLowerCase();
    if (!allowedExtensions.any((ext) => fileName.endsWith(ext))) {
      return 'Only .jpg, .png, .pdf allowed';
    }

    return null;
  }

  /// Pick multiple files from device storage
  Future<void> _pickFiles() async {
    try {
      final result = await _picker.pickMultipleMedia();

      if (result.isEmpty) return;

      final newFiles = result.map((xFile) => File(xFile.path)).toList();
      final validFiles = <File>[];
      final errors = <String>[];

      for (final file in newFiles) {
        final error = _validateFile(file);
        if (error != null) {
          errors.add('${file.path.split('/').last}: $error');
        } else {
          validFiles.add(file);
        }
      }

      setState(() {
        selectedFiles.addAll(validFiles);
      });

      if (errors.isNotEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${validFiles.length} file(s) added.\n${errors.join('\n')}'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking files: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  /// Remove a file from selected files list
  void _removeFile(int index) {
    setState(() {
      selectedFiles.removeAt(index);
    });
  }

  /// Convert File list to MultipartFile list for API
  Future<List<MultipartFile>> _filesToMultipart() async {
    final multipartFiles = <MultipartFile>[];
    for (final file in selectedFiles) {
      final bytes = await file.readAsBytes();
      final fileName = file.path.split('/').last;
      multipartFiles.add(
        MultipartFile.fromBytes(
          bytes,
          filename: fileName,
        ),
      );
    }
    return multipartFiles;
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDepartment == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a department')),
      );
      return;
    }

    if (_selectedService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a related service')),
      );
      return;
    }

    setState(() => _submitting = true);

    final provider = context.read<SupportTicketsProvider>();

    // Convert selected files to MultipartFile
    List<MultipartFile>? multipartAttachments;
    if (selectedFiles.isNotEmpty) {
      multipartAttachments = await _filesToMultipart();
    }

    final success = await provider.createTicket(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNo: _phoneController.text.trim(),
      departmentId: _departmentToId(_selectedDepartment),
      relatedServiceId: _serviceToId(_selectedService),
      priority: _priorityToInt(_selectedPriority),
      subject: _subjectController.text.trim(),
      message: _messageController.text.trim(),
      bookingId: null, // fill if you attach a booking later
      attachments: multipartAttachments,
    );

    setState(() => _submitting = false);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Support ticket created successfully'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to create ticket, please try again'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(
        centerTitle: false,
        leading: BackButton(color: Colors.white),
        title: Text(
          'Create New Support Request',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name
              Text(
                'Name',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Enter your name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Email
              Text(
                'Email Address',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Enter your email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Email is required';
                  }
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value!)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Phone
              Text(
                'Mobile Number',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'Enter your phone number',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Phone number is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Department
              Text(
                'Department',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                ),
                initialValue: _selectedDepartment,
                hint: const Text('Select a department'),
                items: departments.map((dept) {
                  return DropdownMenuItem(
                    value: dept,
                    child: Text(dept),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedDepartment = value;
                  });
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Related Service
              Text(
                'Related Service',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                ),
                initialValue: _selectedService,
                hint: const Text('Select a service'),
                items: services.map((service) {
                  return DropdownMenuItem(
                    value: service,
                    child: Text(service),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedService = value;
                  });
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Priority
              Text(
                'Priority',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedPriority,
                items: priorities.map((priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child: Text(priority),
                  );
                }).toList(),
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 14,
                ),
                onChanged: (value) {
                  setState(() {
                    _selectedPriority = value;
                  });
                },
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              // Subject
              Text(
                'Subject',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _subjectController,
                decoration: InputDecoration(
                  hintText: 'Brief subject of your issue',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Subject is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Message
              Text(
                'Message',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _messageController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Describe your issue in detail',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Message is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Attachments
              Text(
                'Attachments',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _submitting ? null : _pickFiles,
                icon: const Icon(Icons.attach_file),
                label: const Text('Choose Files'),
              ),
              const SizedBox(height: 8),
              Text(
                'Allowed: .jpg, .png, .pdf (Max: 2MB each)',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 12),

              // Display selected files
              if (selectedFiles.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selected Files (${selectedFiles.length})',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: selectedFiles.length,
                      itemBuilder: (context, index) {
                        final file = selectedFiles[index];
                        final fileName = file.path.split('/').last;
                        final sizeKB = (file.lengthSync() / 1024).toStringAsFixed(2);

                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.insert_drive_file,
                                size: 20,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      fileName,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '$sizeKB KB',
                                      style: GoogleFonts.poppins(
                                        fontSize: 10,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () => _removeFile(index),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                splashRadius: 16,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),

              const SizedBox(height: 32),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: _submitting ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _submitting ? null : _onSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: _submitting
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : const Text('Submit'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
