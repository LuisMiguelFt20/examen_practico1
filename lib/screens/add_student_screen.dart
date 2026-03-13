// lib/screens/add_student_screen.dart
// Pantalla para registrar un nuevo estudiante en la aplicación

import 'package:flutter/material.dart'; // Librería principal de Flutter para la interfaz
import 'package:go_router/go_router.dart'; // Librería para manejar la navegación entre pantallas
import '../models/student.dart'; // Importa el modelo Student
import '../services/student_store.dart'; // Importa el almacenamiento local de estudiantes

// Widget con estado porque el formulario cambia durante la ejecución
class AddStudentScreen extends StatefulWidget {

  // Constructor del widget
  const AddStudentScreen({super.key});

  // Crea el estado del widget
  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

// Clase que maneja el estado de la pantalla
class _AddStudentScreenState extends State<AddStudentScreen> {

  // Clave global para controlar y validar el formulario
  final _formKey = GlobalKey<FormState>();

  // Controladores para leer los datos escritos en cada campo
  final _nameController = TextEditingController(); // Controlador del nombre
  final _idController = TextEditingController(); // Controlador del código
  final _emailController = TextEditingController(); // Controlador del correo
  final _cycleController = TextEditingController(); // Controlador del ciclo

  // Variable para evitar múltiples envíos del formulario
  bool _isSubmitting = false;

  // Método que libera la memoria de los controladores cuando la pantalla se destruye
  @override
  void dispose() {
    _nameController.dispose(); // Libera memoria del campo nombre
    _idController.dispose(); // Libera memoria del campo código
    _emailController.dispose(); // Libera memoria del campo correo
    _cycleController.dispose(); // Libera memoria del campo ciclo
    super.dispose(); // Llama al método dispose de la clase padre
  }

  // Método que se ejecuta cuando se presiona el botón registrar
  void _submitForm() {

    // Si el formulario no es válido se detiene
    if (!_formKey.currentState!.validate()) return;

    // Cambia el estado a enviando
    setState(() {
      _isSubmitting = true;
    });

    // Se crea un nuevo objeto Student con los datos del formulario
    final newStudent = Student(
      id: _idController.text.trim(), // Obtiene el código ingresado
      fullName: _nameController.text.trim(), // Obtiene el nombre ingresado
      email: _emailController.text.trim(), // Obtiene el correo ingresado
      cycle: int.parse(_cycleController.text.trim()), // Convierte el ciclo a número
    );

    // Guarda el estudiante en el almacenamiento local
    StudentStore.instance.addStudent(newStudent);

    // Limpia los campos del formulario
    _nameController.clear(); // Limpia nombre
    _idController.clear(); // Limpia código
    _emailController.clear(); // Limpia correo
    _cycleController.clear(); // Limpia ciclo

    // Cambia nuevamente el estado a no enviando
    setState(() {
      _isSubmitting = false;
    });

    // Muestra un mensaje de confirmación
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${newStudent.fullName} registrado correctamente'), // Mensaje con el nombre del estudiante
      ),
    );

    // Navega nuevamente a la pantalla principal
    context.go('/home');
  }

  // Método que construye la interfaz visual
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Estudiante'), // Título de la pantalla
      ),
      body: Padding(
        padding: const EdgeInsets.all(20), // Espacio alrededor del formulario
        child: Form(
          key: _formKey, // Asocia el formulario con la clave de validación
          child: Column(
            children: [

              // Campo para ingresar el nombre completo
              TextFormField(
                controller: _nameController, // Controlador del campo
                decoration: const InputDecoration(
                  labelText: 'Nombre completo', // Texto que aparece como etiqueta
                ),
                validator: (value) { // Función que valida el campo
                  if (value == null || value.trim().isEmpty) { // Si está vacío
                    return 'Ingrese el nombre'; // Mensaje de error
                  }
                  return null; // Si es válido no hay error
                },
              ),

              const SizedBox(height: 16), // Espacio entre campos

              // Campo para ingresar el código del estudiante
              TextFormField(
                controller: _idController, // Controlador del campo
                decoration: const InputDecoration(
                  labelText: 'Código UAC', // Etiqueta del campo
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) { // Verifica si está vacío
                    return 'Ingrese el código'; // Mensaje de error
                  }
                  return null; // Campo válido
                },
              ),

              const SizedBox(height: 16), // Espacio entre campos

              // ✅ CORRECCIÓN DEL CAMPO EMAIL
              // En este campo se encontraba el BUG #3

              TextFormField(
                controller: _emailController, // Controlador del correo
                keyboardType: TextInputType.emailAddress, // Muestra teclado especial para correos
                decoration: const InputDecoration(
                  labelText: 'Correo', // Etiqueta del campo
                ),
                validator: (value) {

                  // Verifica si el campo está vacío
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingrese el correo';
                  }

                  // 🔴 BUG #3 (ANTES)
                  // El problema estaba en la validación del correo
                  // La expresión regular anterior no permitía validar correctamente
                  // el correo institucional requerido.

                  // ✅ CORRECCIÓN DEL BUG #3
                  // Se corrigió la expresión regular para aceptar únicamente
                  // correos que terminen en @uandina.edu.pe

                  final regex = RegExp(r'^[^@]+@uandina\.edu\.pe$');

                  // Verifica si el correo cumple con el patrón correcto
                  if (!regex.hasMatch(value.trim())) {
                    return 'Debe ser correo @uandina.edu.pe'; // Mensaje de error
                  }

                  return null; // Si cumple la condición el correo es válido
                },
              ),

              const SizedBox(height: 16), // Espacio entre campos

              // Campo para ingresar el ciclo del estudiante
              TextFormField(
                controller: _cycleController, // Controlador del ciclo
                keyboardType: TextInputType.number, // Teclado numérico
                decoration: const InputDecoration(
                  labelText: 'Ciclo', // Etiqueta del campo
                ),
                validator: (value) {

                  // Verifica si el campo está vacío
                  if (value == null || value.trim().isEmpty) {
                    return 'Ingrese el ciclo';
                  }

                  // Convierte el valor a número
                  final cycle = int.tryParse(value);

                  // Verifica si no es número
                  if (cycle == null) {
                    return 'Ingrese un número válido';
                  }

                  // Verifica que el ciclo esté entre 1 y 10
                  if (cycle < 1 || cycle > 10) {
                    return 'El ciclo debe ser entre 1 y 10';
                  }

                  return null; // Campo válido
                },
              ),

              const SizedBox(height: 30), // Espacio antes del botón

              // Botón para registrar estudiante
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitForm, // Si está enviando se desactiva
                child: const Text('Registrar Estudiante'), // Texto del botón
              ),
            ],
          ),
        ),
      ),
    );
  }
}