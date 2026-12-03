// AQL table (ISO 2859-1), ported 1:1 from TexCalc src/utils/formulas.js.

class AqlRange {
  const AqlRange(this.label, this.min, this.max);
  final String label;
  final int min;
  final double max;
}

const List<AqlRange> aqlRanges = [
  AqlRange('2 – 8', 2, 8),
  AqlRange('9 – 15', 9, 15),
  AqlRange('16 – 25', 16, 25),
  AqlRange('26 – 50', 26, 50),
  AqlRange('51 – 90', 51, 90),
  AqlRange('91 – 150', 91, 150),
  AqlRange('151 – 280', 151, 280),
  AqlRange('281 – 500', 281, 500),
  AqlRange('501 – 1200', 501, 1200),
  AqlRange('1201 – 3200', 1201, 3200),
  AqlRange('3201 – 10000', 3201, 10000),
  AqlRange('10001 – 35000', 10001, 35000),
  AqlRange('35001+', 35001, double.infinity),
];

const Map<String, List<int>> _sampleSizes = {
  'G1': [2, 2, 3, 5, 8, 13, 20, 32, 50, 80, 125, 200, 315],
  'G2': [2, 3, 5, 8, 13, 20, 32, 50, 80, 125, 200, 315, 500],
  'G3': [3, 5, 8, 13, 20, 32, 50, 80, 125, 200, 315, 500, 800],
};

/// Each entry is (accept, reject) per lot-size range, per AQL level.
const Map<String, List<(int, int)>> _aqlData = {
  '1.0': [
    (0, 1), (0, 1), (0, 1), (0, 1), (0, 1),
    (0, 1), (1, 2), (1, 2), (2, 3), (3, 4),
    (5, 6), (7, 8), (10, 11),
  ],
  '1.5': [
    (0, 1), (0, 1), (0, 1), (0, 1), (0, 1),
    (1, 2), (1, 2), (2, 3), (3, 4), (5, 6),
    (7, 8), (10, 11), (14, 15),
  ],
  '2.5': [
    (0, 1), (0, 1), (0, 1), (0, 1), (1, 2),
    (1, 2), (2, 3), (3, 4), (5, 6), (7, 8),
    (10, 11), (14, 15), (21, 22),
  ],
  '4.0': [
    (0, 1), (0, 1), (0, 1), (1, 2), (1, 2),
    (2, 3), (3, 4), (5, 6), (7, 8), (10, 11),
    (14, 15), (21, 22), (21, 22),
  ],
};

class AqlResult {
  const AqlResult({required this.range, required this.sample, required this.accept, required this.reject});
  final String range;
  final int sample;
  final int accept;
  final int reject;
}

AqlResult? getAqlResult(int lotSize, String aqlLevel, String inspectionLevel) {
  if (lotSize < 2) return null;
  final rangeIdx = aqlRanges.indexWhere((r) => lotSize >= r.min && lotSize <= r.max);
  if (rangeIdx == -1) return null;
  final samples = _sampleSizes[inspectionLevel] ?? _sampleSizes['G2']!;
  final row = _aqlData[aqlLevel]?[rangeIdx];
  if (row == null) return null;
  return AqlResult(
    range: aqlRanges[rangeIdx].label,
    sample: samples[rangeIdx],
    accept: row.$1,
    reject: row.$2,
  );
}
