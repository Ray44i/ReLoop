import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AdminOrdersHeader extends StatelessWidget {
  final int totalOrders;
  final VoidCallback onBack;
  final VoidCallback onRefresh;

  const AdminOrdersHeader({
    super.key,
    required this.totalOrders,
    required this.onBack,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -44,
            right: -36,
            child: _GlowCircle(size: 150),
          ),
          Positioned(
            bottom: -48,
            left: -34,
            child: _GlowCircle(size: 112),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _HeaderIconButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: onBack,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Admin Orders',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  _HeaderIconButton(
                    icon: Icons.refresh_rounded,
                    onTap: onRefresh,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Track orders and update their status',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _HeaderBadge(
                    icon: Icons.receipt_long_rounded,
                    text: '$totalOrders total orders',
                  ),
                  const _HeaderBadge(
                    icon: Icons.admin_panel_settings_rounded,
                    text: 'Management access',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GlowCircle extends StatelessWidget {
  final double size;

  const _GlowCircle({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _HeaderBadge extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeaderBadge({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 17),
          const SizedBox(width: 7),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
  });

  @override
  State<_HeaderIconButton> createState() => _HeaderIconButtonState();
}

class _HeaderIconButtonState extends State<_HeaderIconButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: pressed ? 0.94 : 1,
      duration: const Duration(milliseconds: 120),
      child: Material(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => pressed = true),
          onTapCancel: () => setState(() => pressed = false),
          onTapUp: (_) => setState(() => pressed = false),
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: 46,
            height: 46,
            child: Icon(widget.icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

class AdminOrderFilterBar extends StatelessWidget {
  final String selectedStatus;
  final ValueChanged<String> onChanged;

  const AdminOrderFilterBar({
    super.key,
    required this.selectedStatus,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // Available admin order status filters.
    final filters = ['All', 'Pending', 'Completed', 'Cancelled'];

    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, index) {
          final item = filters[index];
          final selected = selectedStatus == item;
          final color = _filterColor(item);

          return AnimatedScale(
            scale: selected ? 1.03 : 1,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            child: ChoiceChip(
              selected: selected,
              label: Text(item),
              onSelected: (_) => onChanged(item),
              selectedColor: color,
              backgroundColor: Colors.white,
              shadowColor: color.withValues(alpha: 0.22),
              labelStyle: TextStyle(
                color: selected ? Colors.white : AppColors.textMedium,
                fontWeight: FontWeight.w800,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
                side: BorderSide(
                  color: selected ? color : AppColors.border,
                ),
              ),
              elevation: selected ? 5 : 0,
              pressElevation: 0,
            ),
          );
        },
      ),
    );
  }

  Color _filterColor(String status) {
    final s = status.toLowerCase();

    if (s.contains('complete')) return AppColors.primary;
    if (s.contains('cancel')) return Colors.redAccent;
    if (s.contains('pending')) return Colors.orange;
    return AppColors.primaryDark;
  }
}

class AdminOrderCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String status;
  final String date;
  final VoidCallback? onComplete;
  final VoidCallback? onCancel;

  const AdminOrderCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.date,
    this.onComplete,
    this.onCancel,
  });

  @override
  State<AdminOrderCard> createState() => _AdminOrderCardState();
}

class _AdminOrderCardState extends State<AdminOrderCard> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(widget.status);
    final pending =
        widget.status.toLowerCase().contains('pending');

    return AnimatedScale(
      scale: pressed ? 0.985 : 1,
      duration: const Duration(milliseconds: 120),
      child: InkWell(
        onTapDown: (_) => setState(() => pressed = true),
        onTapCancel: () => setState(() => pressed = false),
        onTapUp: (_) => setState(() => pressed = false),
        borderRadius: BorderRadius.circular(26),
        child: Container(
          margin: const EdgeInsets.only(bottom: 13),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                statusColor.withValues(alpha: 0.045),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: statusColor.withValues(alpha: 0.10),
            ),
            boxShadow: [
              BoxShadow(
                color: statusColor.withValues(alpha: 0.08),
                blurRadius: 24,
                spreadRadius: -4,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      _statusIcon(widget.status),
                      color: statusColor,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontSize: 15.8,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          widget.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textMedium,
                            fontSize: 12.8,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusBadge(
                    text: widget.status,
                    color: statusColor,
                  ),
                ],
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 16,
                    color: AppColors.textMedium.withValues(alpha: 0.9),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.date,
                      style: const TextStyle(
                        color: AppColors.textMedium,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _OrderTimeline(
                status: widget.status,
                color: statusColor,
              ),
              if (widget.onComplete != null || widget.onCancel != null) ...[
                const SizedBox(height: 15),
                Row(
                  children: [
                    if (widget.onCancel != null)
                      Expanded(
                        child: _SoftActionButton(
                          label: 'Cancel',
                          icon: Icons.close_rounded,
                          color: Colors.redAccent,
                          outlined: true,
                          onTap: widget.onCancel!,
                        ),
                      ),
                    if (widget.onCancel != null && widget.onComplete != null)
                      const SizedBox(width: 10),
                    if (widget.onComplete != null)
                      Expanded(
                        child: _SoftActionButton(
                          label: pending ? 'Complete' : 'Done',
                          icon: Icons.check_rounded,
                          color: AppColors.primary,
                          outlined: false,
                          onTap: widget.onComplete!,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _statusIcon(String status) {
    final s = status.toLowerCase();

    if (s.contains('complete')) return Icons.verified_rounded;
    if (s.contains('cancel')) return Icons.cancel_rounded;
    if (s.contains('pending')) return Icons.pending_actions_rounded;
    return Icons.receipt_long_rounded;
  }
// Assign different UI colors based on order status.
  Color _statusColor(String status) {
    final s = status.toLowerCase();

    if (s.contains('complete')) return AppColors.primary;
    if (s.contains('cancel')) return Colors.redAccent;
    if (s.contains('pending')) return Colors.orange;
    return AppColors.textMedium;
  }
}

class _OrderTimeline extends StatelessWidget {
  final String status;
  final Color color;

  const _OrderTimeline({
    required this.status,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final s = status.toLowerCase();
// Timeline state changes dynamically based on the current order status.
    final pendingActive = true;
    final completedActive = s.contains('complete');
    final cancelledActive = s.contains('cancel');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.primarySoft.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          _TimelineStep(
            title: 'Placed',
            active: pendingActive,
            color: AppColors.primary,
          ),
          _TimelineLine(active: completedActive || cancelledActive),
          _TimelineStep(
            title: cancelledActive ? 'Cancelled' : 'Completed',
            active: completedActive || cancelledActive,
            color: color,
          ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final String title;
  final bool active;
  final Color color;

  const _TimelineStep({
    required this.title,
    required this.active,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          active ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 20,
          color: active ? color : AppColors.textMedium.withValues(alpha: 0.35),
        ),
        const SizedBox(height: 5),
        Text(
          title,
          style: TextStyle(
            color: active ? color : AppColors.textMedium,
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _TimelineLine extends StatelessWidget {
  final bool active;

  const _TimelineLine({required this.active});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 22),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary
              : AppColors.textMedium.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

class _SoftActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool outlined;
  final VoidCallback onTap;

  const _SoftActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.outlined,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (outlined) {
      return OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color.withValues(alpha: 0.45)),
          padding: const EdgeInsets.symmetric(vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w900,
          ),
        ),
      );
    }

    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class AdminOrderEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;

  const AdminOrderEmptyState({
    super.key,
    this.title = 'No orders found',
    this.subtitle = 'Orders will appear here once users start placing them.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            AppColors.primarySoft.withValues(alpha: 0.45),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: AppColors.primary,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.w900,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textMedium,
              fontSize: 13,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String text;
  final Color color;

  const _StatusBadge({
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}