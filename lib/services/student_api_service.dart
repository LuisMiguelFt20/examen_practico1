// lib/services/student_api_service.dart
//
// Servicio HTTP encargado de comunicarse con la API mock
// para obtener la lista de estudiantes desde el servidor.

import 'dart:convert'; // Permite convertir JSON ↔ objetos Dart
import 'package:http/http.dart' as http; // Librería para hacer peticiones HTTP
import '../models/student.dart'; // Importa el modelo Student

// Clase que maneja la comunicación con la API
class StudentApiService {

  // URL base del servidor mock
  // 10.0.2.2 permite que el emulador Android acceda al localhost de la PC
  static const String _baseUrl = 'http://10.0.2.2:3000';

  /// Método que obtiene la lista de estudiantes desde la API
  /// Retorna un Future porque la operación HTTP es asíncrona
  Future<List<Student>> fetchStudents() async {

    try {

      // Realiza una petición GET al endpoint /students
      final response = await http.get(
        Uri.parse('$_baseUrl/students'), // Construye la URL completa
        headers: {
          'Content-Type': 'application/json', // Indica que se trabaja con JSON
        },
      );

      // 🔧 BUG #1 CORREGIDO
      // Antes la condición estaba incorrecta (!= 200)
      // Ahora se verifica correctamente que la respuesta sea exitosa
      if (response.statusCode == 200) {

        // Convierte el JSON recibido en una lista dinámica
        final List<dynamic> jsonList = jsonDecode(response.body);

        // Convierte cada elemento JSON en un objeto Student
        return jsonList
            .map((json) => Student.fromJson(json))
            .toList();

      } else {

        // Si el servidor responde con error, se lanza una excepción
        throw Exception(
          'Error al cargar estudiantes. Código: ${response.statusCode}',
        );
      }

    } catch (e) {

      // Si ocurre un problema de red o conexión
      throw Exception('Fallo de conexión: $e');
    }
  }

  /// Método opcional para verificar si el servidor está activo
  Future<bool> checkConnection() async {

    try {

      // Intenta hacer una petición simple al servidor
      final response = await http.get(Uri.parse(_baseUrl));

      // Devuelve true si el servidor responde correctamente
      return response.statusCode == 200;

    } catch (_) {

      // Si hay error de conexión devuelve false
      return false;
    }
  }
}