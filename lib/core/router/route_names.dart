abstract final class AppRoutes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const login = '/login';
  static const ownerRegistration = '/register/owner';
  static const home = '/home';
  static const join = '/join';
  static const requests = '/requests';
  static const pending = '/pending';
  static const invitation = '/invitation';
  static const employees = '/employees';
  static const employeeDetail = '/employees/:employeeId';
  static const employeeEdit = '/employees/:employeeId/edit';
  static const inviteEmployee = '/employees/invite';
  static const ownerJoinRequests = '/join-requests';
  static const ownerJoinRequestDetail = '/join-requests/:requestId';
  static const organization = '/organization';
  static const organizationSetup = '/organization/setup';
  static const editOrganization = '/organization/edit';
  static const schedule = '/schedule';
  static const attendance = '/attendance';
  static const attendanceHistory = '/attendance/history';
  static const attendanceDetail = '/attendance/:attendanceId';
  static const myScheduleDetail = '/my-schedule/:assignmentId';
  static const scheduleCreate = '/schedule/create';
  static const scheduleManage = '/schedule/manage';
  static const scheduleDetail = '/schedule/:assignmentId';
  static const scheduleEdit = '/schedule/:assignmentId/edit';
  static const shifts = '/schedule/shifts';
  static const shiftCreate = '/schedule/shifts/create';
  static const shiftEdit = '/schedule/shifts/:shiftId/edit';
  static const more = '/more';
  static const editProfile = '/profile/edit';
  static const team = '/team';
  static const permission = '/permission';

  static String employeeDetailPath(String employeeId) =>
      '/employees/${Uri.encodeComponent(employeeId)}';
  static String employeeEditPath(String employeeId) =>
      '${employeeDetailPath(employeeId)}/edit';
  static String ownerJoinRequestDetailPath(String requestId) =>
      '/join-requests/${Uri.encodeComponent(requestId)}';
  static String shiftEditPath(String shiftId) =>
      '/schedule/shifts/${Uri.encodeComponent(shiftId)}/edit';

  static String scheduleCreatePath(String date, {String? shiftId}) =>
      '$scheduleCreate?date=${Uri.encodeQueryComponent(date)}'
      '${shiftId == null ? '' : '&shiftId=${Uri.encodeQueryComponent(shiftId)}'}';

  static String scheduleManagePath(String date, {required String shiftId}) =>
      '$scheduleManage?date=${Uri.encodeQueryComponent(date)}'
      '&shiftId=${Uri.encodeQueryComponent(shiftId)}';

  static String scheduleDetailPath(String assignmentId) =>
      '/schedule/${Uri.encodeComponent(assignmentId)}';

  static String myScheduleDetailPath(String assignmentId) =>
      '/my-schedule/${Uri.encodeComponent(assignmentId)}';

  static String attendanceDetailPath(String attendanceId) =>
      '/attendance/${Uri.encodeComponent(attendanceId)}';

  static String scheduleEditPath(String assignmentId) =>
      '${scheduleDetailPath(assignmentId)}/edit';
}

String? safeAuthReturnPath(String? path) {
  if (path == null) return null;
  final uri = Uri.tryParse(path);
  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      uri.hasQuery ||
      uri.hasFragment ||
      !uri.path.startsWith('/') ||
      uri.path.startsWith('//')) {
    return null;
  }

  const allowedRoutes = [
    AppRoutes.home,
    AppRoutes.join,
    AppRoutes.requests,
    AppRoutes.pending,
    AppRoutes.employees,
    AppRoutes.employeeDetail,
    AppRoutes.employeeEdit,
    AppRoutes.inviteEmployee,
    AppRoutes.ownerJoinRequests,
    AppRoutes.ownerJoinRequestDetail,
    AppRoutes.organizationSetup,
    AppRoutes.editOrganization,
    AppRoutes.schedule,
    AppRoutes.scheduleCreate,
    AppRoutes.scheduleManage,
    AppRoutes.scheduleDetail,
    AppRoutes.scheduleEdit,
    AppRoutes.shifts,
    AppRoutes.shiftCreate,
    AppRoutes.shiftEdit,
    AppRoutes.attendance,
    AppRoutes.attendanceHistory,
    AppRoutes.attendanceDetail,
    AppRoutes.myScheduleDetail,
    AppRoutes.more,
    AppRoutes.editProfile,
    AppRoutes.team,
    AppRoutes.permission,
  ];
  final segments = uri.pathSegments;
  final isKnownRoute = allowedRoutes.any((route) {
    final routeSegments = Uri.parse(route).pathSegments;
    if (routeSegments.length != segments.length) return false;
    for (var index = 0; index < segments.length; index++) {
      final expected = routeSegments[index];
      if (expected.startsWith(':')) {
        if (segments[index].isEmpty) return false;
      } else if (segments[index] != expected) {
        return false;
      }
    }
    return true;
  });

  return isKnownRoute ? uri.path : null;
}

class InvitationLoginIntent {
  const InvitationLoginIntent(this.token);

  final String token;
}
