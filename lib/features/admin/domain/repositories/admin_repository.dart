import '../../../auth/domain/models/app_user.dart';
import '../../../auth/domain/models/user_role.dart';
import '../models/content_report.dart';
import '../models/invitation_template.dart';
import '../models/platform_config.dart';
import '../models/platform_stats.dart';

abstract class AdminRepository {
  Future<PlatformStats> getPlatformStats();

  Future<List<AppUser>> listUsers({int limit = 50});

  Future<void> updateUserRole({
    required String uid,
    required UserRole role,
  });

  Future<void> upsertUserProfile(AppUser user);

  Future<PlatformConfig> getPlatformConfig();

  Future<void> savePlatformConfig(PlatformConfig config);

  Future<List<InvitationTemplate>> listInvitationTemplates({
    bool activeOnly = false,
  });

  Future<InvitationTemplate> createInvitationTemplate(InvitationTemplate t);

  Future<void> updateInvitationTemplate(InvitationTemplate t);

  Future<void> deleteInvitationTemplate(String id);

  Future<List<ContentReport>> listReports({int limit = 50});

  Future<ContentReport> createReport(ContentReport report);

  Future<void> updateReportStatus({
    required String reportId,
    required ReportStatus status,
  });
}
