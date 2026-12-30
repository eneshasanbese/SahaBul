/// Backend'in adresi; sonunda `/` ve `/api` yoktur.
///
/// Uygulama ek ayar olmadan açılsın diye varsayılanı yayındaki backend'dir. Başka
/// backend için `--dart-define=API_BASE_URL=<adres>` verilir.
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://sahabul.onrender.com',
);
