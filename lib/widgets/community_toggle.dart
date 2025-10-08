import 'package:flutter/material.dart';
import 'package:wayfare/utils/constants.dart';

class CommunityToggle extends StatelessWidget {
  final bool isUbMode;
  final bool isUbStudent;
  final String language;
  final Function(bool) onToggle;

  const CommunityToggle({
    super.key,
    required this.isUbMode,
    required this.isUbStudent,
    required this.language,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton(
            context: context,
            text: LocalizedStrings.get('open_community', language),
            isActive: !isUbMode,
            onTap: () => onToggle(false),
            icon: Icons.public,
          ),
          _buildToggleButton(
            context: context,
            text: LocalizedStrings.get('ub_community', language),
            isActive: isUbMode,
            onTap: isUbStudent ? () => onToggle(true) : null,
            icon: Icons.school,
            disabled: !isUbStudent,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required BuildContext context,
    required String text,
    required bool isActive,
    required VoidCallback? onTap,
    required IconData icon,
    bool disabled = false,
  }) {
    Color activeColor = Theme.of(context).primaryColor;
    Color inactiveColor = Colors.grey[600]!;
    
    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: disabled 
                  ? Colors.grey[400]
                  : isActive 
                      ? Colors.white 
                      : inactiveColor,
            ),
            const SizedBox(width: 4),
            Text(
              text,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: disabled 
                    ? Colors.grey[400]
                    : isActive 
                        ? Colors.white 
                        : inactiveColor,
              ),
            ),
            if (disabled) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.lock,
                size: 12,
                color: Colors.grey[400],
              ),
            ],
          ],
        ),
      ),
    );
  }
}