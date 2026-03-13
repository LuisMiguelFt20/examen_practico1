// lib/screens/home_screen.dart
//
// Pantalla principal que muestra la lista de estudiantes
// combinando estudiantes locales + estudiantes obtenidos desde la API.
// Usa FutureBuilder para manejar estados asincrónicos.
// Incluye diseño responsivo con LayoutBuilder.

import 'package:flutter/material.dart'; // Widgets principales de Flutter
import 'package:go_router/go_router.dart'; // Navegación entre pantallas
import '../models/student.dart'; // Modelo Student
import '../services/student_api_service.dart'; // Servicio que consume la API
import '../services/student_store.dart'; // Almacén local de estudiantes

// Widget principal de la pantalla
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// Estado del widget HomeScreen
class _HomeScreenState extends State<HomeScreen> {

  // Variable que almacenará el Future con la lista de estudiantes
  late Future<List<Student>> _futureStudents;

  // Instancia del servicio API
  final StudentApiService _apiService = StudentApiService();

  // ✅ CORRECCIÓN DEL BUG #2
  // Antes la GlobalKey estaba dentro del método build().
  // Esto era incorrecto porque build() se ejecuta muchas veces
  // cuando Flutter reconstruye la interfaz.
  // Al recrearse la GlobalKey en cada build se perdía la referencia
  // del Scaffold y se generaba un error de arquitectura Flutter.
  // La solución fue declarar la GlobalKey como variable del State
  // para que se mantenga durante todo el ciclo de vida del widget.
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Método que se ejecuta al iniciar el widget
  @override
  void initState() {
    super.initState();

    // Se obtiene la lista de estudiantes desde la API
    _futureStudents = _apiService.fetchStudents();
  }

  // Método para actualizar la lista
  void _refreshList() {
    setState(() {
      // Vuelve a llamar a la API
      _futureStudents = _apiService.fetchStudents();
    });
  }

  @override
  Widget build(BuildContext context) {

    // Scaffold es la estructura básica de la pantalla
    return Scaffold(
      key: _scaffoldKey, // Asocia la clave del Scaffold
      backgroundColor: const Color(0xFFF5F7FA),

      // Barra superior
      appBar: AppBar(
        title: const Text(
          'Directorio UAC',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1A3A5C),
        iconTheme: const IconThemeData(color: Colors.white),

        // Botones de la barra
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar lista',
            onPressed: _refreshList, // Llama al método refrescar
          ),
        ],
      ),

      // FutureBuilder maneja los estados de la llamada HTTP
      body: FutureBuilder<List<Student>>(

        // Future que contiene los estudiantes
        future: _futureStudents,

        builder: (context, snapshot) {

          // Estado 1: cargando datos
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    color: Color(0xFF2E75B6),
                  ),
                  SizedBox(height: 16),
                  Text('Cargando directorio...'),
                ],
              ),
            );
          }

          // Estado 2: error de conexión
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),

                  // Muestra el error
                  Text(
                    'No se pudo conectar a la API.\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),

                  const SizedBox(height: 16),

                  // Botón para reintentar
                  ElevatedButton.icon(
                    onPressed: _refreshList,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          // Estado 3: datos recibidos

          // Estudiantes obtenidos desde la API
          final apiStudents = snapshot.data ?? [];

          // Estudiantes almacenados localmente
          final localStudents = StudentStore.instance.localStudents;

          // Combina ambas listas
          final allStudents = [...apiStudents, ...localStudents];

          // Si no hay estudiantes
          if (allStudents.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay estudiantes registrados.\nPresiona + para agregar uno.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          // LayoutBuilder permite crear diseño responsivo
          return LayoutBuilder(
            builder: (context, constraints) {

              // Si el ancho es mayor o igual a 600px
              // se usa grid (tablet / desktop)
              if (constraints.maxWidth >= 600) {

                return GridView.builder(
                  padding: const EdgeInsets.all(16),

                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // 2 columnas
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 3.0,
                  ),

                  itemCount: allStudents.length,

                  itemBuilder: (context, index) {
                    return _StudentCard(
                      student: allStudents[index],
                    );
                  },
                );

              } else {

                // Si es pantalla pequeña se usa lista
                return ListView.builder(
                  padding: const EdgeInsets.all(16),

                  itemCount: allStudents.length,

                  itemBuilder: (context, index) {
                    return _StudentCard(
                      student: allStudents[index],
                    );
                  },
                );
              }
            },
          );
        },
      ),

      // Botón flotante para agregar estudiante
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/add'), // Navega a la pantalla agregar
        backgroundColor: const Color(0xFF2E75B6),
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text(
          'Nuevo',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Tarjeta reutilizable para mostrar estudiantes
// ─────────────────────────────────────────────
class _StudentCard extends StatelessWidget {

  // Constructor que recibe un estudiante
  const _StudentCard({required this.student});

  final Student student;

  @override
  Widget build(BuildContext context) {

    return Card(
      elevation: 2,

      // Bordes redondeados
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),

      child: ListTile(

        // Al tocar navega al detalle
        onTap: () => context.push('/detail/${student.id}'),

        // Avatar con inicial del estudiante
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF1A3A5C),

          child: Text(
            student.fullName.isNotEmpty
                ? student.fullName[0].toUpperCase()
                : '?',

            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Nombre del estudiante
        title: Text(
          student.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),

        // Información adicional
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              student.id,
              style: const TextStyle(color: Color(0xFF2E75B6)),
            ),
            Text('Ciclo ${student.cycle}'),
          ],
        ),

        // Icono de navegación
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.grey,
        ),

        isThreeLine: true,
      ),
    );
  }
}