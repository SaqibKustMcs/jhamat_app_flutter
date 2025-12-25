import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../Constants/colors.dart';

class ReportPostDialog extends StatelessWidget {
  final Function(String reason, String? description) onReport;

  const ReportPostDialog({super.key, required this.onReport});

  @override
  Widget build(BuildContext context) {
    String selectedReason = 'spam';
    final TextEditingController descriptionController = TextEditingController();

    return Dialog(
      backgroundColor: cardColor.value,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Report Post',
              style: TextStyle(
                fontSize: 20,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w700,
                color: darkGrey.value,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Please select a reason for reporting this post',
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Nunito Sans",
                color: grey2.value,
              ),
            ),
            SizedBox(height: 20),
            _buildReasonOption('spam', 'Spam', selectedReason, (value) => selectedReason = value),
            _buildReasonOption('inappropriate', 'Inappropriate Content', selectedReason, (value) => selectedReason = value),
            _buildReasonOption('harassment', 'Harassment or Bullying', selectedReason, (value) => selectedReason = value),
            _buildReasonOption('false_information', 'False Information', selectedReason, (value) => selectedReason = value),
            _buildReasonOption('violence', 'Violence or Dangerous Content', selectedReason, (value) => selectedReason = value),
            _buildReasonOption('other', 'Other', selectedReason, (value) => selectedReason = value),
            SizedBox(height: 16),
            Text(
              'Additional Details (Optional)',
              style: TextStyle(
                fontSize: 14,
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: darkGrey.value,
              ),
            ),
            SizedBox(height: 8),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              maxLength: 500,
              style: TextStyle(fontSize: 14, fontFamily: "Nunito Sans", color: darkGrey.value),
              decoration: InputDecoration(
                hintText: 'Provide more details about your report...',
                hintStyle: TextStyle(color: grey2.value),
                filled: true,
                fillColor: background.value,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: grey2.value.withOpacity(0.3)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: grey2.value.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryColor.value, width: 2),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "Nunito Sans",
                      color: grey2.value,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    final description = descriptionController.text.trim();
                    onReport(selectedReason, description.isEmpty ? null : description);
                    Get.back();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: errorTxtColor.value,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    'Report',
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "Nunito Sans",
                      color: btnTxtColor.value,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReasonOption(String value, String label, String selected, Function(String) onChanged) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => onChanged(value),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected == value ? primaryColor.value : grey2.value,
                  width: 2,
                ),
                color: selected == value ? primaryColor.value : Colors.transparent,
              ),
              child: selected == value
                  ? Icon(Icons.check, size: 14, color: btnTxtColor.value)
                  : null,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: "Nunito Sans",
                  color: darkGrey.value,
                  fontWeight: selected == value ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

