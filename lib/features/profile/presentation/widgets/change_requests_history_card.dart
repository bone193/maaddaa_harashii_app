import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/profile_change_request_model.dart';

class ChangeRequestsHistoryCard extends StatelessWidget {
  final List<ProfileChangeRequestModel> requests;
  final VoidCallback onRequestNew;

  const ChangeRequestsHistoryCard({
    super.key,
    required this.requests,
    required this.onRequestNew,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.amberBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.history_edu_rounded,
                        color: AppColors.amberGold,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'Iyyannoowwan Jijjiirraa (Change Requests)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                ),
                onPressed: onRequestNew,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: Text('Haaraa', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          SizedBox(height: 10),

          if (requests.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceBg(context),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: AppColors.textSecondary(context)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Iyyannoon jijjiirraa dhiyaate hin jiru. Ganda ykn Mandhee jijjiiruuf "Haaraa" tuqaa.',
                      style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context)),
                    ),
                  ),
                ],
              ),
            )
          else
            ...requests.take(3).map((req) {
              Color statusBg;
              Color statusFg;
              String statusLabel;
              IconData statusIcon;

              switch (req.status) {
                case ChangeRequestStatus.approved:
                  statusBg = const Color(0xFFDCFCE7);
                  statusFg = const Color(0xFF16A34A);
                  statusLabel = 'Mirkanaa\'eera';
                  statusIcon = Icons.check_circle_rounded;
                  break;
                case ChangeRequestStatus.rejected:
                  statusBg = const Color(0xFFFFE4E6);
                  statusFg = const Color(0xFFE11D48);
                  statusLabel = 'Kufaa Ta\'eera';
                  statusIcon = Icons.cancel_rounded;
                  break;
                case ChangeRequestStatus.pending:
                  statusBg = const Color(0xFFFEF3C7);
                  statusFg = const Color(0xFFD97706);
                  statusLabel = 'Eeggachaa Jira';
                  statusIcon = Icons.access_time_rounded;
                  break;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border(context)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          req.requestType == ChangeRequestType.kebeleVillage
                              ? 'Ganda & Mandhee'
                              : 'Odeeffannoo Dhuunfaa',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 11, color: statusFg),
                              const SizedBox(width: 3),
                              Text(
                                statusLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: statusFg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    if (req.requestType == ChangeRequestType.kebeleVillage)
                      Text(
                        '${req.oldKebeleName ?? "Duraanii"} -> ${req.newKebeleName ?? "Haaraa"} (${req.newVillageName ?? ""})',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context)),
                      )
                    else if (req.requestedValue != null)
                      Text(
                        'Jijjiirraa: ${req.requestedValue}',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary(context)),
                      ),
                    SizedBox(height: 3),
                    Text(
                      'Sababa: "${req.reason}"',
                      style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.textSecondary(context)),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
