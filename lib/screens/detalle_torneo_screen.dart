import 'package:flutter/material.dart';

import '../models/torneo.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_text_field.dart';
import '../widgets/tarjeta_participante.dart';

class DetalleTorneoScreen extends StatefulWidget {
  final Torneo torneo;

  const DetalleTorneoScreen({super.key, required this.torneo});

  @override
  State<DetalleTorneoScreen> createState() => _DetalleTorneoScreenState();
}

class _DetalleTorneoScreenState extends State<DetalleTorneoScreen> {
  final TextEditingController _controladorNombre = TextEditingController();

  @override
  void dispose() {
    _controladorNombre.dispose();
    super.dispose();
  }

  void _agregarParticipante() {
    final String nombre = _controladorNombre.text.trim();

    if (nombre.isEmpty) {
      AppFeedback.show(
        context,
        message: 'Ingresá un nombre para el participante.',
        type: AppFeedbackType.error,
      );
      return;
    }

    final bool agregado = widget.torneo.agregarParticipante(nombre);

    if (agregado) {
      setState(() {});
      _controladorNombre.clear();
      AppFeedback.show(
        context,
        message: '$nombre fue agregado.',
        type: AppFeedbackType.success,
      );
    } else {
      AppFeedback.show(
        context,
        message: 'El torneo ya está lleno (${widget.torneo.maxParticipantes} participantes).',
        type: AppFeedbackType.error,
      );
    }
  }

  void _mostrarDialogoEditarParticipante(int index) {
    final TextEditingController nombreController = TextEditingController(
      text: widget.torneo.participantes[index].nombre,
    );
    String? errorNombre;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            void cerrar() {
              nombreController.dispose();
              Navigator.pop(dialogContext);
            }

            void guardar() {
              final String nombre = nombreController.text.trim();
              setStateDialog(() {
                errorNombre = nombre.isEmpty ? 'Ingresá un nombre.' : null;
              });

              if (errorNombre != null) {
                AppFeedback.show(
                  context,
                  message: 'Revisá el nombre del participante.',
                  type: AppFeedbackType.error,
                );
                return;
              }

              setState(() {
                widget.torneo.editarParticipante(index, nombre);
              });

              cerrar();
              AppFeedback.show(
                context,
                message: 'Participante actualizado.',
                type: AppFeedbackType.success,
              );
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              title: const Text(
                'Editar participante',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              content: AppTextField(
                controller: nombreController,
                label: 'Nombre del participante',
                icon: Icons.person_outline,
                errorText: errorNombre,
                onSubmitted: (_) => guardar(),
              ),
              actions: [
                TextButton(
                  onPressed: cerrar,
                  child: const Text('Cancelar'),
                ),
                ElevatedButton.icon(
                  onPressed: guardar,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: const Text('Guardar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    elevation: 0,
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

  Future<void> _eliminarParticipante(int index) async {
    final String nombre = widget.torneo.participantes[index].nombre;
    final bool confirmado = await AppDialogs.confirm(
      context,
      title: 'Eliminar participante',
      message: '¿Querés eliminar a "$nombre" del torneo?',
      confirmLabel: 'Eliminar',
      icon: Icons.person_remove_outlined,
      accentColor: Colors.redAccent,
      destructive: true,
    );

    if (!confirmado) return;

    setState(() {
      widget.torneo.eliminarParticipante(index);
    });
    AppFeedback.show(
      context,
      message: '$nombre eliminado.',
      type: AppFeedbackType.info,
    );
  }

  void _iniciarTorneo() {
    AppFeedback.show(
      context,
      message: 'Función futura a agregar.',
      type: AppFeedbackType.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Torneo torneo = widget.torneo;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: Text(
          torneo.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _infoChip(Icons.group, '${torneo.participantes.length}/${torneo.maxParticipantes}', 'Participantes'),
                  _infoChip(Icons.tune, torneo.formato.etiqueta, 'Formato'),
                  _infoChip(Icons.pending, _estadoActual(torneo), 'Estado'),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                'Inscripción de participantes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _controladorNombre,
                      label: 'Nombre del participante',
                      icon: Icons.person_outline,
                      onSubmitted: (_) => _agregarParticipante(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _agregarParticipante,
                    icon: const Icon(Icons.person_add),
                    label: const Text('Agregar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            ),
            if (torneo.formato.esVacio)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: _notice(
                  icon: Icons.info_outline,
                  text: 'Este torneo todavía no tiene formato. Editalo desde la pantalla principal para elegir uno.',
                ),
              ),
            const SizedBox(height: 12),
            if (torneo.participantes.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Todavía no hay participantes inscriptos.',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: torneo.participantes.length,
                itemBuilder: (context, index) {
                  return TarjetaParticipante(
                    participante: torneo.participantes[index],
                    posicion: index + 1,
                    onEditar: () => _mostrarDialogoEditarParticipante(index),
                    onEliminar: () => _eliminarParticipante(index),
                  );
                },
              ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                onPressed: _iniciarTorneo,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Iniciar torneo'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _estadoActual(Torneo torneo) {
    if (torneo.formato.esVacio) return 'Sin formato';
    return 'Inscripción';
  }

  Widget _notice({required IconData icon, required String text}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: Color(0xFF365A8C), height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoChip(IconData icono, String valor, String etiqueta) {
    return Flexible(
      child: Column(
        children: [
          Icon(icono, color: Colors.blueAccent, size: 28),
          const SizedBox(height: 4),
          Text(
            valor,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          Text(
            etiqueta,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
