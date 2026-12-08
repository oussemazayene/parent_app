/// Safe JSON readers: the API returns numbers, but be tolerant of strings.
double asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

int asInt(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

String asString(dynamic value) => value == null ? '' : value.toString();
