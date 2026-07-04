import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class DropWiseHome extends StatefulWidget {
  const DropWiseHome({super.key});

  @override
  State<DropWiseHome> createState() => _DropWiseHomeState();
}

class _DropWiseHomeState extends State<DropWiseHome> {
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _prixController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();

  File? _selectedFile;
  String? _fileName;
  bool _isLoading = false;
  bool _isHovering = false;
  double _opacity = 0.0;
  String _fileType = ''; // 'image' ou 'video'

  // Palette DropWise Premium
  static const Color bleuDropWise = Color(0xFF4D9FFF);
  static const Color vertDropWise = Color(0xFF6EE7B7);
  static const Color textPrimary = Color(0xFF003366);

  // Listes des extensions supportées
  static const List<String> imageExtensions = [
    'png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp', 
    'heic', 'heif', 'tiff', 'tif', 'ico', 'svg', 
    'raw', 'cr2', 'nef', 'arw', 'dng'
  ];
  
  static const List<String> videoExtensions = [
    'mp4', 'mov', 'avi', 'mkv', 'wmv', 'flv', 
    'webm', 'm4v', '3gp', 'mpeg', 'mpg', 'mts',
    'm2ts', 'ts', 'mxf', 'rm', 'rmvb'
  ];

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _opacity = 1.0;
        });
      }
    });
  }

  @override
  void dispose() {
    _nomController.dispose();
    _descController.dispose();
    _prixController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      // Accepter TOUS les types de fichiers (images + vidéos)
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          // Images
          'png', 'jpg', 'jpeg', 'gif', 'bmp', 'webp', 
          'heic', 'heif', 'tiff', 'tif', 'ico', 'svg', 
          'raw', 'cr2', 'nef', 'arw', 'dng',
          // Vidéos
          'mp4', 'mov', 'avi', 'mkv', 'wmv', 'flv', 
          'webm', 'm4v', '3gp', 'mpeg', 'mpg', 'mts',
          'm2ts', 'ts', 'mxf', 'rm', 'rmvb'
        ],
        allowMultiple: false,
        withData: true,
      );
      
      if (result != null && result.files.single.path != null) {
        final file = result.files.single;
        final extension = file.name.split('.').last.toLowerCase();
        
        setState(() {
          _selectedFile = File(file.path!);
          _fileName = file.name;
          
          if (imageExtensions.contains(extension)) {
            _fileType = 'image';
          } else if (videoExtensions.contains(extension)) {
            _fileType = 'video';
          } else {
            _fileType = 'media';
          }
        });
      }
    } catch (e) {
      _showSnackBar('Erreur lors de la sélection', Colors.red, Icons.error_outline_rounded);
    }
  }

  Future<void> _submitToN8n(String typeAction) async {
    if (_nomController.text.isEmpty) {
      _showSnackBar(
        'Veuillez entrer le nom du produit',
        const Color(0xFFEF4444),
        Icons.warning_rounded,
      );
      return;
    }

    if (_descController.text.isEmpty) {
      _showSnackBar(
        'Veuillez entrer une description',
        const Color(0xFFEF4444),
        Icons.warning_rounded,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      var uri = Uri.parse('http://localhost:5678/webhook/publier-campagne');
      var request = http.MultipartRequest('POST', uri);

      request.fields['action'] = typeAction;
      request.fields['nom'] = _nomController.text;
      request.fields['description'] = _descController.text;
      request.fields['prix'] = _prixController.text;
      request.fields['contact'] = _contactController.text;
      request.fields['file_type'] = _fileType;

      if (_selectedFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath('data', _selectedFile!.path),
        );
      }

      var response = await request.send();

      if (response.statusCode == 200) {
        if (mounted) {
          _showSnackBar(
            '🎉 Campagne envoyée avec succès !',
            vertDropWise,
            Icons.check_circle_rounded,
          );
          _clearForm();
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Erreur: $e', Colors.red, Icons.error_outline_rounded);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnackBar(String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
        elevation: 0,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _clearForm() {
    _nomController.clear();
    _descController.clear();
    _prixController.clear();
    _contactController.clear();
    setState(() {
      _selectedFile = null;
      _fileName = null;
      _fileType = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFF0FAF5),
              Color(0xFFE8F5FE),
              Color(0xFFF5FCF8),
            ],
          ),
        ),
        child: _isLoading
            ? _buildLoadingScreen()
            : SafeArea(
                child: AnimatedOpacity(
                  opacity: _opacity,
                  duration: const Duration(milliseconds: 800),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        _buildHeader(),
                        const SizedBox(height: 32),
                        _buildWelcomeText(),
                        const SizedBox(height: 32),
                        _buildMainCard(),
                        const SizedBox(height: 28),
                        _buildActionButtons(),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  // ==================== HEADER ====================
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'DropWise',
          style: TextStyle(
            color: Color(0xFF0066CC),
            fontWeight: FontWeight.w800,
            fontSize: 32,
            letterSpacing: -0.5,
            shadows: [
              Shadow(
                blurRadius: 8,
                color: Colors.black12,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF4D9FFF), Color(0xFF6EE7B7)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4D9FFF).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Text(
            'BETA',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }

  // ==================== WELCOME ====================
  Widget _buildWelcomeText() {
    return Column(
      children: [
        const Text(
          'Créez votre campagne',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.bold,
            color: Color(0xFF003366),
            letterSpacing: -0.5,
            shadows: [
              Shadow(
                blurRadius: 8,
                color: Colors.black12,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Laissez notre IA générer du contenu percutant pour vos réseaux sociaux',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: const Color(0xFF336699).withOpacity(0.8),
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // ==================== MAIN CARD ====================
  Widget _buildMainCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Détails de la campagne',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF003366),
            ),
          ),
          const SizedBox(height: 24),
          
          // Nom du produit
          _buildTextField(
            controller: _nomController,
            label: 'Nom du produit',
            icon: Icons.inventory_2_outlined,
          ),
          const SizedBox(height: 16),
          
          // Description
          _buildTextField(
            controller: _descController,
            label: 'Description du produit',
            icon: Icons.description_outlined,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          
          // Prix + Contact
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _prixController,
                  label: 'Prix',
                  icon: Icons.euro_outlined,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  controller: _contactController,
                  label: 'Contact',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildFileUploadZone(),
        ],
      ),
    );
  }

  // ==================== TEXT FIELD ====================
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Color(0xFF003366),
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: const Color(0xFF6688AA),
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        prefixIcon: Icon(icon, color: const Color(0xFF4D9FFF).withOpacity(0.5), size: 22),
        filled: true,
        fillColor: const Color(0xFFF0F6FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: const Color(0xFF4D9FFF).withOpacity(0.1),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF4D9FFF), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      ),
    );
  }

  // ==================== FILE UPLOAD ====================
  Widget _buildFileUploadZone() {
    // Icône et texte selon le type de fichier
    IconData fileIcon;
    String fileLabel;
    String fileSubLabel;
    
    if (_selectedFile == null) {
      fileIcon = _isHovering ? Icons.cloud_upload_rounded : Icons.cloud_upload_outlined;
      fileLabel = 'Importer un média';
      fileSubLabel = 'Toutes les photos (PNG, JPG, GIF, RAW...) • Toutes les vidéos (MP4, MOV, AVI...)';
    } else if (_fileType == 'image') {
      fileIcon = Icons.image_rounded;
      fileLabel = _fileName!;
      fileSubLabel = '🖼️ Image prête à être utilisée ✓';
    } else if (_fileType == 'video') {
      fileIcon = Icons.videocam_rounded;
      fileLabel = _fileName!;
      fileSubLabel = '🎬 Vidéo prête à être utilisée ✓';
    } else {
      fileIcon = Icons.insert_drive_file_rounded;
      fileLabel = _fileName!;
      fileSubLabel = '📁 Fichier prêt à être utilisé ✓';
    }

    return InkWell(
      onTap: _pickFile,
      onHover: (value) => setState(() => _isHovering = value),
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _selectedFile == null
              ? const Color(0xFF4D9FFF).withOpacity(0.04)
              : const Color(0xFF6EE7B7).withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _selectedFile == null
                ? (_isHovering
                    ? const Color(0xFF4D9FFF)
                    : const Color(0xFF4D9FFF).withOpacity(0.15))
                : const Color(0xFF4D9FFF),
            width: _selectedFile == null ? (_isHovering ? 2.5 : 1.5) : 2.5,
          ),
          boxShadow: _isHovering && _selectedFile == null
              ? [
                  BoxShadow(
                    color: const Color(0xFF4D9FFF).withOpacity(0.10),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [],
        ),
        child: _selectedFile == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF4D9FFF).withOpacity(0.1),
                          const Color(0xFF6EE7B7).withOpacity(0.1),
                        ],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      fileIcon,
                      color: const Color(0xFF4D9FFF),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    fileLabel,
                    style: TextStyle(
                      color: const Color(0xFF4D9FFF).withOpacity(0.8),
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    fileSubLabel,
                    style: TextStyle(
                      color: const Color(0xFF88AACC),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF6EE7B7).withOpacity(0.2),
                          const Color(0xFF4D9FFF).withOpacity(0.2),
                        ],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      fileIcon,
                      color: const Color(0xFF4D9FFF),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    fileLabel,
                    style: const TextStyle(
                      color: Color(0xFF003366),
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    fileSubLabel,
                    style: TextStyle(
                      color: const Color(0xFF4D9FFF),
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  // ==================== ACTION BUTTONS ====================
  Widget _buildActionButtons() {
    return Column(
      children: [
        // Bouton 1 : Générer une image
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _submitToN8n('generer_image'),
            icon: const Icon(Icons.image_rounded, color: Colors.white, size: 22),
            label: const Text(
              'Générer une image',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4D9FFF),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              shadowColor: const Color(0xFF4D9FFF).withOpacity(0.3),
            ),
          ),
        ),
        const SizedBox(height: 12),
        
        // Bouton 2 : Générer une vidéo
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _submitToN8n('generer_video'),
            icon: const Icon(Icons.videocam_rounded, color: Colors.white, size: 22),
            label: const Text(
              'Générer une vidéo',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6EE7B7),
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              shadowColor: const Color(0xFF6EE7B7).withOpacity(0.3),
            ),
          ),
        ),
        const SizedBox(height: 12),
        
        // Bouton 3 : Publier directement
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              if (_selectedFile == null) {
                _showSnackBar(
                  'Veuillez importer un média d\'abord',
                  const Color(0xFFF59E0B),
                  Icons.warning_rounded,
                );
                return;
              }
              _submitToN8n('publier_direct');
            },
            icon: Icon(Icons.send_rounded, color: const Color(0xFF4D9FFF), size: 22),
            label: const Text(
              'Publier directement',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4D9FFF),
                letterSpacing: 0.3,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF4D9FFF),
              side: const BorderSide(color: Color(0xFF4D9FFF), width: 2),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==================== LOADING ====================
  Widget _buildLoadingScreen() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const SizedBox(
              height: 48,
              width: 48,
              child: CircularProgressIndicator(
                color: Color(0xFF4D9FFF),
                strokeWidth: 4,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Envoi en cours...',
            style: TextStyle(
              color: const Color(0xFF003366).withOpacity(0.8),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Veuillez patienter quelques instants',
            style: TextStyle(
              color: const Color(0xFF6688AA).withOpacity(0.7),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}