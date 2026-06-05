import 'participante.dart';

enum FormatoTorneo {
  vacio,
  mejorDe3,
  mejorDe5,
  porPuntos,
}

extension FormatoTorneoTexto on FormatoTorneo {
  String get etiqueta {
    switch (this) {
      case FormatoTorneo.vacio:
        return 'Vacio';
      case FormatoTorneo.mejorDe3:
        return 'Mejor de 3';
      case FormatoTorneo.mejorDe5:
        return 'Mejor de 5';
      case FormatoTorneo.porPuntos:
        return 'Por puntos';
    }
  }

  bool get esVacio => this == FormatoTorneo.vacio;
}

class Torneo {
  String nombre;
  int maxParticipantes;
  FormatoTorneo formato;
  List<Participante> participantes;

  Torneo({
    required this.nombre,
    required this.maxParticipantes,
    this.formato = FormatoTorneo.vacio,
  }) : participantes = [];

  bool agregarParticipante(String nombre) {
    if (participantes.length >= maxParticipantes) return false;
    participantes.add(Participante(nombre: nombre));
    return true;
  }

  void eliminarParticipante(int index) {
    participantes.removeAt(index);
  }

  void editarParticipante(int index, String nombre) {
    participantes[index].nombre = nombre;
  }

  void editar({
    required String nombre,
    int? maxParticipantes,
    FormatoTorneo? formato,
  }) {
    this.nombre = nombre;
    if (maxParticipantes != null) {
      this.maxParticipantes = maxParticipantes;
    }
    if (formato != null) {
      this.formato = formato;
    }
  }
}
