import 'package:tangrao/data/database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:tangrao/core/localization/localization_provider.dart';
import 'package:tangrao/features/setting/widgets/editGroup/group_avatar.dart';

class GroupDragData {
  final String groupId;
  final String groupName;
  final double groupAmount;
  final String? iconKey;
  final String? imagePath;

  const GroupDragData({
    required this.groupId,
    required this.groupName,
    required this.groupAmount,
    this.iconKey,
    this.imagePath,
  });
}

class GroupCard extends StatefulWidget {
  final String groupName;
  final String groupId;
  final int groupCount;
  final double groupAmount;
  final String? iconKey;
  final String? imagePath;
  final List<MyData> transactions;
  final double percentage;
  final bool savingsGoalEnabled;
  final double savingsGoalAmount;

  final void Function(GroupDragData source)? onTransferDrop;

  const GroupCard({
    super.key,
    required this.groupName,
    required this.groupId,
    required this.groupCount,
    required this.groupAmount,
    this.iconKey,
    this.imagePath,
    required this.transactions,
    required this.percentage,
    this.savingsGoalEnabled = false,
    this.savingsGoalAmount = 0,
    this.onTransferDrop,
  });

  @override
  State<GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<GroupCard>
    with SingleTickerProviderStateMixin {
  bool _isHovering = false;
  late AnimationController _glowController;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  GroupDragData get _dragData => GroupDragData(
    groupId: widget.groupId,
    groupName: widget.groupName,
    groupAmount: widget.groupAmount,
    iconKey: widget.iconKey,
    imagePath: widget.imagePath,
  );

  bool get _hasImage =>
      widget.imagePath != null && widget.imagePath!.isNotEmpty;

  /// Background layer: group image with gradient, or light surface for icon mode.
  Widget _buildBackground(ThemeData theme) {
    if (_hasImage) {
      return Stack(
        fit: StackFit.expand,
        children: [
          buildGroupImage(widget.imagePath!, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0),
                  Colors.black.withValues(alpha: 1),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return Container(color: theme.colorScheme.surface);
  }

  /// Icon overlay shown only in icon mode (white box with icon).
  Widget? _buildIconOverlay(ThemeData theme) {
    if (_hasImage) return null;
    return Positioned(
      top: 12.r,
      right: 12.r,
      child: Container(
        width: 44.w,
        height: 44.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: theme.colorScheme.outline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: GroupAvatar(
          iconKey: widget.iconKey,
          size: 40.w,
          borderRadius: 10.r,
          iconColor: theme.colorScheme.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locProvider = Provider.of<LocalizationProvider>(context);
    final iconOverlay = _buildIconOverlay(theme);

    return LongPressDraggable<GroupDragData>(
      data: _dragData,
      delay: const Duration(milliseconds: 350),
      onDragStarted: () {
        HapticFeedback.mediumImpact();
      },

      // ────────── Feedback (floating card) ──────────
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.06,
          child: SizedBox(
            height: 140.h,
            width: MediaQuery.of(context).size.width / 2 - 30.w,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14.r),
                    child: _buildBackground(theme),
                  ),
                ),

                if (iconOverlay != null)
                  Positioned(
                    top: 12.h,
                    left: 8.w,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7.r),
                      child: iconOverlay,
                    ),
                  ),

                Positioned.fill(
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: EdgeInsets.all(12.r),
                      child: _CardContent(
                        theme: theme,
                        locProvider: locProvider,
                        groupName: widget.groupName,
                        groupAmount: widget.groupAmount,
                        savingsGoalEnabled: widget.savingsGoalEnabled,
                        savingsGoalAmount: widget.savingsGoalAmount,
                        isOnImage: _hasImage,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

      // ────────── Child When Dragging ──────────
      childWhenDragging: Opacity(
        opacity: 0.25,
        child: _buildCardShell(theme, locProvider, isHovering: false),
      ),
      child: DragTarget<GroupDragData>(
        onWillAcceptWithDetails: (details) {
          return details.data.groupId != widget.groupId;
        },

        // On Accept With Details
        onAcceptWithDetails: (details) {
          setState(() => _isHovering = false);
          HapticFeedback.lightImpact();
          widget.onTransferDrop?.call(details.data);
        },

        onMove: (details) {
          if (!_isHovering) setState(() => _isHovering = true);
        },

        onLeave: (_) {
          if (_isHovering) setState(() => _isHovering = false);
        },

        builder: (context, candidateData, rejectedData) {
          return _buildCardShell(
            theme,
            locProvider,
            isHovering: _isHovering || candidateData.isNotEmpty,
          );
        },
      ),
    );
  }

  // ────────── Build Card Shell ──────────
  Widget _buildCardShell(
    ThemeData theme,
    LocalizationProvider locProvider, {
    required bool isHovering,
  }) {
    final iconOverlay = _buildIconOverlay(theme);
    return AnimatedBuilder(
      animation: _glowAnim,
      builder: (context, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 130.h,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: theme.colorScheme.secondary, width: 3.w),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: _buildBackground(theme),
                ),
              ),

              if (iconOverlay != null)
                Positioned(
                  top: 12.h,
                  left: 8.w,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(7.r),
                    child: iconOverlay,
                  ),
                ),

              Positioned.fill(
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(
                    padding: EdgeInsets.all(12.r),
                    child: _CardContent(
                      theme: theme,
                      locProvider: locProvider,
                      groupName: widget.groupName,
                      groupAmount: widget.groupAmount,
                      savingsGoalEnabled: widget.savingsGoalEnabled,
                      savingsGoalAmount: widget.savingsGoalAmount,
                      isOnImage: _hasImage,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ────────── Card Content (shared between normal & feedback) ──────────

class _CardContent extends StatelessWidget {
  final ThemeData theme;
  final LocalizationProvider locProvider;
  final String groupName;
  final double groupAmount;
  final bool savingsGoalEnabled;
  final double savingsGoalAmount;
  final bool isOnImage;

  const _CardContent({
    required this.theme,
    required this.locProvider,
    required this.groupName,
    required this.groupAmount,
    required this.savingsGoalEnabled,
    required this.savingsGoalAmount,
    required this.isOnImage,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isOnImage
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurface;
    final subtitleColor = isOnImage
        ? Colors.white.withValues(alpha: 0.6)
        : theme.colorScheme.onSurface.withValues(alpha: 0.6);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          groupName,
          style: TextStyle(color: textColor, fontSize: 12.sp),
        ),

        Row(
          children: [
            Text(
              locProvider.formatAmount(groupAmount),
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const Spacer(),

            if (savingsGoalEnabled && savingsGoalAmount > 0) ...[
              Text(
                locProvider.formatAmount(savingsGoalAmount),
                style: TextStyle(color: subtitleColor, fontSize: 11.sp),
              ),
            ],
          ],
        ),

        if (savingsGoalEnabled && savingsGoalAmount > 0) ...[
          SizedBox(height: 8.h),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20.r),
                child: LinearProgressIndicator(
                  value: (groupAmount / savingsGoalAmount).clamp(0.0, 1.0),
                  backgroundColor: isOnImage
                      ? Colors.white.withValues(alpha: 0.3)
                      : ThemeColors.subtitle,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                  minHeight: 4.h,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
