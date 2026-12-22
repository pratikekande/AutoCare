import '../services/api_service.dart';

enum LoadStatus { initial, loading, success, failure }

enum FormStatus { loading, ready, submitting, success, failure }

String errorText(Object e) =>
    e is ApiException ? e.message : 'Something went wrong. Please try again.';
