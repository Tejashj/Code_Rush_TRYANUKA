/// Pure-Dart tensor reshaping helpers replacing `tflite_flutter`'s extension
/// so ML code compiles cleanly on both Native and Flutter Web.
List<List<List<List<double>>>> reshape4dDouble(
  List<double> flat,
  int b,
  int h,
  int w,
  int c,
) {
  int idx = 0;
  return List.generate(
    b,
    (_) => List.generate(
      h,
      (_) => List.generate(
        w,
        (_) => List.generate(c, (_) => flat[idx++]),
      ),
    ),
  );
}

List<List<List<double>>> create3dDoubleBuffer(int d0, int d1, int d2) {
  return List.generate(
    d0,
    (_) => List.generate(
      d1,
      (_) => List<double>.filled(d2, 0.0),
    ),
  );
}

List<List<double>> create2dDoubleBuffer(int d0, int d1) {
  return List.generate(d0, (_) => List<double>.filled(d1, 0.0));
}
