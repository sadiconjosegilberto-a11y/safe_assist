class MaramagAddressData {
  static List<String> _puroks(int count) =>
      List.generate(count, (i) => 'Purok ${i + 1}');

  static final Map<String, List<String>> _barangayPuroks = {
    'Anahawon': _puroks(7),
    'Bagongsilang': _puroks(6),
    'Base Camp': _puroks(10),
    'Bayabason': _puroks(7),
    'Camp 1': _puroks(10),
    'Colambugon': _puroks(6),
    'Dagumba-an': _puroks(8),
    'Danggawan': _puroks(7),
    'Dologon': _puroks(12),
    'Kiharong': _puroks(5),
    'Kisanday': _puroks(8),
    'Kuya': _puroks(8),
    'La Roxas': _puroks(6),
    'North Poblacion': _puroks(12),
    'Panadtalan': _puroks(9),
    'Panalsalan': _puroks(6),
    'San Miguel': _puroks(8),
    'San Roque': _puroks(7),
    'South Poblacion': _puroks(12),
    'Tubigon': _puroks(6),
  };

  static List<String> get barangays => _barangayPuroks.keys.toList();

  static List<String> puroksForBarangay(String barangay) {
    return _barangayPuroks[barangay.trim()] ?? _puroks(10);
  }
}
