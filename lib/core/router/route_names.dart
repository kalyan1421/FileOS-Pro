class RouteNames {
  RouteNames._();

  // Auth
  static const String login = 'login';
  static const String otp = 'otp';

  // Shell (web)
  static const String dashboard = 'dashboard';
  static const String budget = 'budget';
  static const String revenue = 'revenue';
  static const String schedule = 'schedule';
  static const String callsheets = 'callsheets';
  static const String departments = 'departments';
  static const String talent = 'talent';
  static const String locations = 'locations';
  static const String distribution = 'distribution';
  static const String documents = 'documents';
  static const String admin = 'admin';

  // Investor
  static const String investorDashboard = 'investor_dashboard';
}

class RoutePaths {
  RoutePaths._();

  static const String login = '/auth/login';
  static const String otp = '/auth/otp';

  static const String dashboard = '/dashboard';
  static const String budget = '/budget';
  static const String budgetPo = '/budget/po';
  static const String budgetPettyCash = '/budget/petty-cash';
  static const String budgetVendors = '/budget/vendors';
  static const String revenue = '/revenue';
  static const String revenueDeals = '/revenue/deals';
  static const String revenueBoxOffice = '/revenue/box-office';
  static const String schedule = '/schedule';
  static const String callsheets = '/callsheets';
  static const String callsheetsCreate = '/callsheets/create';
  static const String callsheetsDpr = '/callsheets/dpr';
  static String callsheetPreview(String id) => '/callsheets/$id/preview';
  static const String departments = '/departments';
  static const String talent = '/talent';
  static const String locations = '/locations';
  static const String distribution = '/distribution';
  static const String documents = '/documents';
  static const String admin = '/admin';

  static const String investorDashboard = '/investor/dashboard';
}
