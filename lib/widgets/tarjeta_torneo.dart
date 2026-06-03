import 'package:flutter/material.dart';

import '../models/torneo.dart';

class TarjetaTorneo extends StatelessWidget {
  final Torneo torneo;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;
  final VoidCallback onAbrir;

  const TarjetaTorneo({
    super.key,
    required this.torneo,
    required this.onEditar,
    required this.onEliminar,
    required this.onAbrir,
  });

  @override
  Widget build(BuildContext context) {
    final Color estadoColor = torneo.finalizado
        ? Colors.green
        : torneo.formato.esVacio
            ? Colors.orange
            : Colors.blueAccent;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE4E9F2)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: estadoColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            torneo.finalizado ? Icons.emoji_events : Icons.sports_esports,
            color: estadoColor,
            size: 26,
          ),
        ),
        title: Text(
          torneo.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${torneo.participantes.length}/${torneo.maxParticipantes} participantes · ${torneo.formato.etiqueta}',
                style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563)),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: estadoColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _estado,
                  style: TextStyle(fontSize: 12, color: estadoColor, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.open_in_new, color: Colors.blueAccent),
              tooltip: 'Abrir torneo',
              onPressed: onAbrir,
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Color(0xFF64748B)),
              tooltip: 'Editar torneo',
              onPressed: onEditar,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              tooltip: 'Eliminar torneo',
              onPressed: onEliminar,
            ),
          ],
        ),
      ),
    );
  }

  String get _estado {
    if (torneo.finalizado) return 'Finalizado';
    if (torneo.formato.esVacio) return 'Sin formato';
    if (torneo.fases.isEmpty) return 'Inscripción abierta';
    if (torneo.formato.esPorPuntos) return 'En curso (${torneo.fases.length} rondas)';
    return 'En curso (fase ${torneo.fases.length})';
  }
}
