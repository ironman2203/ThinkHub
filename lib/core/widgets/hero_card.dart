import 'package:flutter/material.dart';
import '../theme/tokens.dart';

/// Premium card widget with elevation, icon, and status indicator
/// Replaces flat list tiles with production-quality design
class HeroCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? icon;
  final Color? statusColor;
  final VoidCallback? onTap;
  final Widget? trailing;
  final double? progress;

  const HeroCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon,
    this.statusColor,
    this.onTap,
    this.trailing,
    this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: ThinkHubTokens.spacingMd),
      child: Material(
        elevation: ThinkHubTokens.elevationSm,
        borderRadius: BorderRadius.circular(ThinkHubTokens.radiusMd),
        color: ThinkHubTokens.backgroundWhite,
        child: InkWell(
          borderRadius: BorderRadius.circular(ThinkHubTokens.radiusMd),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(ThinkHubTokens.spacingLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Icon Container
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (statusColor ?? ThinkHubTokens.primary)
                            .withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(ThinkHubTokens.radiusSm),
                      ),
                      child: icon ??
                          Icon(
                            Icons.group,
                            color: statusColor ?? ThinkHubTokens.primary,
                            size: ThinkHubTokens.iconMd,
                          ),
                    ),
                    const SizedBox(width: ThinkHubTokens.spacingMd),

                    // Title & Subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: ThinkHubTokens.textPrimary,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: ThinkHubTokens.textSecondary,
                                ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Trailing widget
                    if (trailing != null) ...[
                      const SizedBox(width: ThinkHubTokens.spacingSm),
                      trailing!,
                    ],
                  ],
                ),

                // Progress bar (if provided)
                if (progress != null) ...[
                  const SizedBox(height: ThinkHubTokens.spacingMd),
                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(ThinkHubTokens.radiusXs),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: ThinkHubTokens.divider,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        statusColor ?? ThinkHubTokens.primary,
                      ),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(progress! * 100).toInt()}% Complete',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: ThinkHubTokens.textSecondary,
                          fontSize: 11,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
