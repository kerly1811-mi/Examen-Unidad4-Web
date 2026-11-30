// URL base de la API, sin "/v1" al final.
// Se define al ejecutar:
//   flutter run --dart-define=API_URL=http://10.0.2.2:<puerto>
const String apiUrl = String.fromEnvironment('API_URL');
