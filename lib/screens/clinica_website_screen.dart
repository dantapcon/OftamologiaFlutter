// lib/screens/clinica_website_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/clinica_model.dart';
import '../models/estilos_model.dart';
import '../services/clinica_service.dart';

class ClinicaWebsiteScreen extends StatefulWidget {
  final ClinicaModel clinica;

  const ClinicaWebsiteScreen({
    super.key,
    required this.clinica,
  });

  @override
  State<ClinicaWebsiteScreen> createState() => _ClinicaWebsiteScreenState();
}

class _ClinicaWebsiteScreenState extends State<ClinicaWebsiteScreen> {
  final ClinicaService _clinicaService = ClinicaService();
  EstilosModel? _estilos;
  bool _isLoading = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadEstilos();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadEstilos() async {
    try {
      final estilos = await _clinicaService.getEstilosByClinicaId(widget.clinica.id!);
      setState(() {
        _estilos = estilos;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar estilos: $e')),
        );
      }
    }
  }

  void _scrollToSection(String sectionId) {
    double position = 0;
    switch (sectionId) {
      case 'inicio':
        position = 0;
        break;
      case 'quienes-somos':
        position = 300;
        break;
      case 'mision-vision':
        position = 600;
        break;
      case 'contacto':
        position = 900;
        break;
    }
    
    _scrollController.animateTo(
      position,
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Cargando...'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final estilos = _estilos!;
    final clinica = widget.clinica;

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // AppBar con navegación
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            pinned: true,
            backgroundColor: estilos.colorPrimarioColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      estilos.colorPrimarioColor,
                      estilos.colorSecundarioColor,
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: 'Página web de ${clinica.titulo}'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Enlace copiado al portapapeles')),
                  );
                },
              ),
            ],
          ),

          // Navigation Bar
          SliverPersistentHeader(
            pinned: true,
            delegate: _NavigationBarDelegate(
              estilos: estilos,
              onTap: _scrollToSection,
            ),
          ),

          // Content
          SliverList(
            delegate: SliverChildListDelegate([
              _buildHeroSection(estilos, clinica),
              _buildQuienesSomosSection(estilos, clinica),
              _buildMisionVisionSection(estilos, clinica),
              _buildContactSection(estilos, clinica),
              _buildFooter(estilos, clinica),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSection(EstilosModel estilos, ClinicaModel clinica) {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            estilos.colorPrimarioColor,
            estilos.colorSecundarioColor,
          ],
        ),
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned.fill(
            child: Opacity(
              opacity: 0.1,
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/pattern.png'),
                    repeat: ImageRepeat.repeat,
                  ),
                ),
              ),
            ),
          ),
          
          // Header content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Logo y título
                Row(
                  children: [
                    // Logo
                    if (clinica.logoUrl != null && clinica.logoUrl!.isNotEmpty)
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedNetworkImage(
                            imageUrl: clinica.logoUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.white.withOpacity(0.1),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.white.withOpacity(0.1),
                              child: const Icon(
                                Icons.remove_red_eye,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.remove_red_eye,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    
                    const SizedBox(width: 20),
                    
                    // Título y lema
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            clinica.titulo,
                            style: TextStyle(
                              fontSize: estilos.tamanoFuenteDouble + 8,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: estilos.fuenteTitulo,
                            ),
                          ),
                          if (clinica.lema != null && clinica.lema!.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              clinica.lema!,
                              style: TextStyle(
                                fontSize: estilos.tamanoFuenteDouble,
                                color: Colors.white.withOpacity(0.9),
                                fontFamily: estilos.fuentePrincipal,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                
                const Spacer(),
                
                // Contact info
                Row(
                  children: [
                    if (clinica.telefono != null && clinica.telefono!.isNotEmpty)
                      _buildContactItem(
                        Icons.phone,
                        clinica.telefono!,
                        estilos,
                      ),
                    
                    const SizedBox(width: 24),
                    
                    if (clinica.email != null && clinica.email!.isNotEmpty)
                      _buildContactItem(
                        Icons.email,
                        clinica.email!,
                        estilos,
                      ),
                    
                    const SizedBox(width: 24),
                    
                    if (clinica.direccion != null && clinica.direccion!.isNotEmpty)
                      _buildContactItem(
                        Icons.location_on,
                        clinica.direccion!,
                        estilos,
                      ),
                  ],
                ),
                
                const SizedBox(height: 32),
                
                // Hero content
                Column(
                  children: [
                    Text(
                      'Cuidamos tu Visión',
                      style: TextStyle(
                        fontSize: estilos.tamanoFuenteDouble + 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: estilos.fuenteTitulo,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Tecnología de vanguardia y atención personalizada para el cuidado integral de sus ojos',
                      style: TextStyle(
                        fontSize: estilos.tamanoFuenteDouble + 2,
                        color: Colors.white.withOpacity(0.9),
                        fontFamily: estilos.fuentePrincipal,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => _scrollToSection('quienes-somos'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: estilos.colorPrimarioColor,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(estilos.radioBordeBoton),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.arrow_downward),
                          const SizedBox(width: 8),
                          Text(
                            'Conocer Más',
                            style: TextStyle(
                              fontFamily: estilos.fuentePrincipal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String text, EstilosModel estilos) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: estilos.tamanoFuenteDouble - 2,
              fontFamily: estilos.fuentePrincipal,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildQuienesSomosSection(EstilosModel estilos, ClinicaModel clinica) {
    return Container(
      padding: const EdgeInsets.all(32),
      color: estilos.colorFondoColor,
      child: Column(
        children: [
          Text(
            'Quiénes Somos',
            style: TextStyle(
              fontSize: estilos.tamanoFuenteDouble + 10,
              fontWeight: FontWeight.bold,
              color: estilos.colorPrimarioColor,
              fontFamily: estilos.fuenteTitulo,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Conoce nuestra historia y experiencia',
            style: TextStyle(
              fontSize: estilos.tamanoFuenteDouble,
              color: estilos.colorTextoColor.withOpacity(0.7),
              fontFamily: estilos.fuentePrincipal,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 32),
          
          Container(
            width: 80,
            height: 4,
            decoration: BoxDecoration(
              color: estilos.colorAcentoColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          const SizedBox(height: 32),
          
          Text(
            clinica.quienesSomos,
            style: TextStyle(
              fontSize: estilos.tamanoFuenteDouble + 2,
              height: 1.8,
              color: estilos.colorTextoColor,
              fontFamily: estilos.fuentePrincipal,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMisionVisionSection(EstilosModel estilos, ClinicaModel clinica) {
    return Container(
      padding: const EdgeInsets.all(32),
      color: Colors.grey[50],
      child: Column(
        children: [
          Text(
            'Misión y Visión',
            style: TextStyle(
              fontSize: estilos.tamanoFuenteDouble + 10,
              fontWeight: FontWeight.bold,
              color: estilos.colorPrimarioColor,
              fontFamily: estilos.fuenteTitulo,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Nuestro propósito y objetivos',
            style: TextStyle(
              fontSize: estilos.tamanoFuenteDouble,
              color: estilos.colorTextoColor.withOpacity(0.7),
              fontFamily: estilos.fuentePrincipal,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 32),
          
          Row(
            children: [
              Expanded(
                child: _buildMissionVisionCard(
                  title: 'Misión',
                  content: clinica.mision,
                  color: estilos.colorPrimarioColor,
                  estilos: estilos,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: _buildMissionVisionCard(
                  title: 'Visión',
                  content: clinica.vision,
                  color: estilos.colorAcentoColor,
                  estilos: estilos,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMissionVisionCard({
    required String title,
    required String content,
    required Color color,
    required EstilosModel estilos,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: color, width: 5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: estilos.tamanoFuenteDouble + 4,
              fontWeight: FontWeight.bold,
              color: color,
              fontFamily: estilos.fuenteTitulo,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            content,
            style: TextStyle(
              fontSize: estilos.tamanoFuenteDouble,
              height: 1.6,
              color: estilos.colorTextoColor,
              fontFamily: estilos.fuentePrincipal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection(EstilosModel estilos, ClinicaModel clinica) {
    return Container(
      padding: const EdgeInsets.all(32),
      color: estilos.colorFondoColor,
      child: Column(
        children: [
          Text(
            'Contacto',
            style: TextStyle(
              fontSize: estilos.tamanoFuenteDouble + 10,
              fontWeight: FontWeight.bold,
              color: estilos.colorPrimarioColor,
              fontFamily: estilos.fuenteTitulo,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          
          Wrap(
            spacing: 32,
            runSpacing: 16,
            children: [
              if (clinica.direccion != null && clinica.direccion!.isNotEmpty)
                _buildContactInfo(
                  Icons.location_on,
                  'Dirección',
                  clinica.direccion!,
                  estilos,
                ),
              if (clinica.telefono != null && clinica.telefono!.isNotEmpty)
                _buildContactInfo(
                  Icons.phone,
                  'Teléfono',
                  clinica.telefono!,
                  estilos,
                ),
              if (clinica.email != null && clinica.email!.isNotEmpty)
                _buildContactInfo(
                  Icons.email,
                  'Email',
                  clinica.email!,
                  estilos,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContactInfo(IconData icon, String label, String value, EstilosModel estilos) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: estilos.colorPrimarioColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: estilos.colorPrimarioColor),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: estilos.colorPrimarioColor,
                fontFamily: estilos.fuentePrincipal,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: estilos.colorTextoColor,
                fontFamily: estilos.fuentePrincipal,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooter(EstilosModel estilos, ClinicaModel clinica) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            estilos.colorPrimarioColor,
            estilos.colorSecundarioColor,
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      clinica.titulo,
                      style: TextStyle(
                        fontSize: estilos.tamanoFuenteDouble + 4,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: estilos.fuenteTitulo,
                      ),
                    ),
                    if (clinica.lema != null && clinica.lema!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        clinica.lema!,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontFamily: estilos.fuentePrincipal,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildSocialIcon(Icons.facebook),
                        const SizedBox(width: 12),
                        _buildSocialIcon(Icons.camera_alt),
                        const SizedBox(width: 12),
                        _buildSocialIcon(Icons.alternate_email),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Servicios',
                      style: TextStyle(
                        fontSize: estilos.tamanoFuenteDouble + 4,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: estilos.fuenteTitulo,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...[
                      'Consultas Oftalmológicas',
                      'Cirugía Refractiva',
                      'Tratamiento de Cataratas',
                      'Cirugía de Retina',
                      'Glaucoma'
                    ].map((servicio) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        servicio,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontFamily: estilos.fuentePrincipal,
                        ),
                      ),
                    )),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 32),
          
          Container(
            height: 1,
            color: Colors.white.withOpacity(0.2),
          ),
          
          const SizedBox(height: 16),
          
          Text(
            '© 2025 ${clinica.titulo}. Todos los derechos reservados.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: estilos.tamanoFuenteDouble - 2,
              fontFamily: estilos.fuentePrincipal,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        icon,
        color: Colors.white,
        size: 18,
      ),
    );
  }
}

class _NavigationBarDelegate extends SliverPersistentHeaderDelegate {
  final EstilosModel estilos;
  final Function(String) onTap;

  _NavigationBarDelegate({required this.estilos, required this.onTap});

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildNavItem('Inicio', 'inicio'),
            _buildNavItem('Quiénes Somos', 'quienes-somos'),
            _buildNavItem('Misión y Visión', 'mision-vision'),
            _buildNavItem('Contacto', 'contacto'),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(String title, String id) {
    return TextButton(
      onPressed: () => onTap(id),
      child: Text(
        title,
        style: TextStyle(
          color: estilos.colorPrimarioColor,
          fontFamily: estilos.fuentePrincipal,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  double get maxExtent => 60.0;

  @override
  double get minExtent => 60.0;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
