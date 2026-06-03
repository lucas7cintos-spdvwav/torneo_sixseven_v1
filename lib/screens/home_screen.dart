import 'package:flutter/material.dart';

import '../models/torneo.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';
import '../widgets/tarjeta_torneo.dart';
import 'detalle_torneo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Torneo> torneos = [];

  final TextEditingController _controladorNombre = TextEditingController();
  final TextEditingController _controladorMaxParticipantes = TextEditingController();

  @override
  void dispose() {
    _controladorNombre.dispose();
    _controladorMaxParticipantes.dispose();
    super.dispose();
  }

  void _mostrarDialogoCrear() {
    _controladorNombre.clear();
    _controladorMaxParticipantes.clear();
    String? errorNombre;
    String? errorMaxParticipantes;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            void guardar() {
              final String nombre = _controladorNombre.text.trim();
              final String maxTexto = _controladorMaxParticipantes.text.trim();
              final int? maxParticipantes = int.tryParse(maxTexto);

              setStateDialog(() {
                errorNombre = nombre.isEmpty ? 'Ingresá un nombre para el torneo.' : null;
                if (maxTexto.isEmpty) {
                  errorMaxParticipantes = 'Ingresá la cantidad máxima.';
                } else if (maxParticipantes == null) {
                  errorMaxParticipantes = 'Ingresá un número válido.';
                } else if (maxParticipantes < 2) {
                  errorMaxParticipantes = 'Debe ser 2 o más.';
                } else {
                  errorMaxParticipantes = null;
                }
              });

              if (errorNombre != null || errorMaxParticipantes != null || maxParticipantes == null) {
                AppFeedback.show(
                  context,
                  message: 'Revisá los campos marcados antes de crear el torneo.',
                  type: AppFeedbackType.error,
                );
                return;
              }

              setState(() {
                torneos.insert(
                  0,
                  Torneo(
                    nombre: nombre,
                    maxParticipantes: maxParticipantes,
                  ),
                );
              });

              Navigator.pop(dialogContext);
              AppFeedback.show(
                context,
                message: 'Torneo "$nombre" creado.',
                type: AppFeedbackType.success,
              );
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
              contentPadding: const EdgeInsets.fromLTRB(24, 18, 24, 10),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: const Text(
                'Crear torneo',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'El formato queda vacío hasta que lo elijas desde editar torneo.',
                    style: TextStyle(fontSize: 13, height: 1.3, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 18),
                  AppTextField(
                    controller: _controladorNombre,
                    label: 'Nombre del torneo',
                    icon: Icons.emoji_events_outlined,
                    errorText: errorNombre,
                    onSubmitted: (_) => guardar(),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: _controladorMaxParticipantes,
                    label: 'Cantidad máxima de participantes',
                    icon: Icons.groups_outlined,
                    keyboardType: TextInputType.number,
                    errorText: errorMaxParticipantes,
                    onSubmitted: (_) => guardar(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton.icon(
                  onPressed: guardar,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Crear'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _mostrarDialogoEditar(int index) {
    final Torneo torneo = torneos[index];
    final bool iniciado = torneo.iniciado;
    final TextEditingController nombreController = TextEditingController(text: torneo.nombre);
    final TextEditingController maxController = TextEditingController(text: torneo.maxParticipantes.toString());
    FormatoTorneo formatoSeleccionado = torneo.formato;
    String? errorNombre;
    String? errorMaxParticipantes;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            List<DropdownMenuItem<FormatoTorneo>> formatosDisponibles() {
              final formatos = <FormatoTorneo>[
                if (torneo.formato.esVacio) FormatoTorneo.vacio,
                FormatoTorneo.mejorDe3,
                FormatoTorneo.mejorDe5,
                FormatoTorneo.porPuntos,
              ];
              return formatos
                  .map(
                    (formato) => DropdownMenuItem(
                      value: formato,
                      child: Text(formato.etiqueta),
                    ),
                  )
                  .toList();
            }

            void guardar() {
              final String nombre = nombreController.text.trim();
              final String maxTexto = maxController.text.trim();
              final int? maxParticipantes = int.tryParse(maxTexto);

              setStateDialog(() {
                errorNombre = nombre.isEmpty ? 'Ingresá un nombre para el torneo.' : null;
                if (!iniciado) {
                  if (maxTexto.isEmpty) {
                    errorMaxParticipantes = 'Ingresá la cantidad máxima.';
                  } else if (maxParticipantes == null) {
                    errorMaxParticipantes = 'Ingresá un número válido.';
                  } else if (maxParticipantes < 2) {
                    errorMaxParticipantes = 'Debe ser 2 o más.';
                  } else if (maxParticipantes < torneo.participantes.length) {
                    errorMaxParticipantes = 'No puede ser menor a los participantes actuales.';
                  } else {
                    errorMaxParticipantes = null;
                  }
                }
              });

              if (errorNombre != null || (!iniciado && (errorMaxParticipantes != null || maxParticipantes == null))) {
                AppFeedback.show(
                  context,
                  message: 'Revisá los campos marcados antes de guardar.',
                  type: AppFeedbackType.error,
                );
                return;
              }

              setState(() {
                torneo.editar(
                  nombre: nombre,
                  maxParticipantes: iniciado ? null : maxParticipantes,
                  formato: iniciado ? null : formatoSeleccionado,
                );
              });

              nombreController.dispose();
              maxController.dispose();
              Navigator.pop(dialogContext);
              AppFeedback.show(
                context,
                message: 'Torneo actualizado.',
                type: AppFeedbackType.success,
              );
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
              contentPadding: const EdgeInsets.fromLTRB(24, 18, 24, 10),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              title: const Text(
                'Editar torneo',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (iniciado)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'El torneo ya empezó. Solo se puede editar el nombre para no alterar fases o puntajes.',
                        style: TextStyle(fontSize: 13, height: 1.3, color: Color(0xFF365A8C)),
                      ),
                    ),
                  AppTextField(
                    controller: nombreController,
                    label: 'Nombre del torneo',
                    icon: Icons.emoji_events_outlined,
                    errorText: errorNombre,
                    onSubmitted: (_) => guardar(),
                  ),
                  const SizedBox(height: 14),
                  AppTextField(
                    controller: maxController,
                    label: 'Cantidad máxima',
                    icon: Icons.groups_outlined,
                    keyboardType: TextInputType.number,
                    errorText: errorMaxParticipantes,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<FormatoTorneo>(
                    value: formatoSeleccionado,
                    items: formatosDisponibles(),
                    onChanged: iniciado
                        ? null
                        : (valor) {
                            if (valor == null) return;
                            setStateDialog(() => formatoSeleccionado = valor);
                          },
                    decoration: InputDecoration(
                      labelText: 'Formato',
                      prefixIcon: const Icon(Icons.tune, size: 20),
                      filled: true,
                      fillColor: const Color(0xFFF6F8FB),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () {
                    final nombre = nombreController.text.trim();

                    if (nombre.isEmpty) {
                      AppFeedback.show(
                        context,
                        message: 'Ingresá un nombre válido.',
                        type: AppFeedbackType.error,
                      );
                      return;
                    }

                    final maxParticipantes =
                        int.tryParse(maxController.text.trim()) ??
                        torneo.maxParticipantes;

                    setState(() {
                      torneo.editar(
                        nombre: nombre,
                        maxParticipantes: iniciado ? null : maxParticipantes,
                        formato: iniciado ? null : formatoSeleccionado,
                      );
                    });

                    Navigator.pop(dialogContext);

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (!mounted) return;

                      AppFeedback.show(
                        context,
                        message: 'Torneo actualizado.',
                        type: AppFeedbackType.success,
                      );
                    });
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _confirmarEliminar(int index) async {
    final Torneo torneo = torneos[index];
    final bool confirmado = await AppDialogs.confirm(
      context,
      title: 'Eliminar torneo',
      message: '¿Seguro que querés eliminar "${torneo.nombre}"? Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar',
      icon: Icons.delete_outline,
      accentColor: Colors.redAccent,
      destructive: true,
    );

    if (!confirmado) return;

    setState(() {
      torneos.removeAt(index);
    });
    AppFeedback.show(
      context,
      message: 'Torneo "${torneo.nombre}" eliminado.',
      type: AppFeedbackType.info,
    );
  }

  void _abrirTorneo(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetalleTorneoScreen(torneo: torneos[index]),
      ),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text(
          'TorneoSixSeven',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: torneos.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sports_esports, size: 80, color: Colors.blueGrey),
                  SizedBox(height: 16),
                  Text(
                    'No hay torneos todavía.',
                    style: TextStyle(fontSize: 18, color: Colors.blueGrey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tocá el botón + para crear uno.',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: torneos.length,
              itemBuilder: (context, index) {
                return TarjetaTorneo(
                  torneo: torneos[index],
                  onEditar: () => _mostrarDialogoEditar(index),
                  onEliminar: () => _confirmarEliminar(index),
                  onAbrir: () => _abrirTorneo(index),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _mostrarDialogoCrear,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo torneo'),
      ),
    );
  }
}
