class Participante {
  String nombre;
  int puntos;

  Participante({required this.nombre, this.puntos = 0});

  Participante copia() {
    return Participante(nombre: nombre, puntos: puntos);
  }
}
