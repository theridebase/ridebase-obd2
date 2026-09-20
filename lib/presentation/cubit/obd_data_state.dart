import '../../domain/entities/obd_data_entity.dart';

abstract class ObdDataState {}

// Uygulama ilk açıldığında
class ObdDataInitial extends ObdDataState {}

// Veri gelmeye başladığında - Burası senin Dashboard'a veri gönderdiğin yer!
class ObdDataReceived extends ObdDataState {
  final ObdDataEntity entity;
  ObdDataReceived(this.entity);
}

// Hata durumunda
class ObdDataError extends ObdDataState {
  final String message;
  ObdDataError(this.message);
}