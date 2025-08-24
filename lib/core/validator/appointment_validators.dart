import 'package:aksoft_app/core/format/kyrgyz_phone_formatter.dart';

String? validateName(String? v) {
  if (v == null || v.trim().isEmpty) return 'Введите имя клиента';
  if (v.trim().length < 2) return 'Слишком короткое имя';
  return null;
}

String? validatePhone(String? v) {
  if (v == null || v.isEmpty) return 'Введите телефон';
  if (!KyrgyzPhoneFormatter.isValid(v)) return 'Формат: +996 XXX XXX XXX';
  return null;
}

String? validateDateTime(DateTime? dt) {
  if (dt == null) return 'Выберите дату и время';
  if (!dt.isAfter(DateTime.now())) return 'Дата/время должны быть в будущем';
  return null;
}

String? validateService(String? id) {
  if (id == null || id.isEmpty) return 'Выберите услугу';
  return null;
}
