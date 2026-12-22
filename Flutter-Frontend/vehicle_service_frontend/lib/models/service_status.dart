enum ServiceStatus {
  overdue,
  dueSoon,
  ok,
  noData;

  static ServiceStatus fromApi(String? value) {
    switch (value) {
      case 'OVERDUE':
        return ServiceStatus.overdue;
      case 'DUE_SOON':
        return ServiceStatus.dueSoon;
      case 'OK':
        return ServiceStatus.ok;
      default:
        return ServiceStatus.noData;
    }
  }
}