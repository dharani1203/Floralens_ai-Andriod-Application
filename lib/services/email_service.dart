// lib/services/email_service.dart
//
// Setup:
//   1. Go to myaccount.google.com → Security → 2-Step Verification → App Passwords
//   2. Create an App Password for "Mail"
//   3. Replace the values below with your Gmail and that 16-char password
//
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server/gmail.dart';

class EmailService {
  // ⚠️  Replace with your credentials
  static const String _senderEmail = 'developer.abn000@gmail.com';
  static const String _appPassword = 'lnpcbxlvqprzorba';

  static bool get _configured =>
      _senderEmail != 'YOUR_GMAIL@gmail.com' &&
      _appPassword != 'YOUR_16CHAR_APP_PASSWORD';

  static Future<void> sendPredictionAlert({
    required String toEmail,
    required String username,
    required String type,
    required String prediction,
    required double confidence,
    required Map<String, dynamic> details,
    required DateTime timestamp,
  }) async {
    // Skip silently if not configured
    if (!_configured) return;

    try {
      final smtpServer = gmail(_senderEmail, _appPassword);
      final confStr = (confidence * 100).toStringAsFixed(2);
      final dateStr =
          '${timestamp.day}/${timestamp.month}/${timestamp.year}  ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';

      final String detailRows = _buildDetailRows(type, details);

      final message = Message()
        ..from = Address(_senderEmail, 'FloraLens AI 🌿')
        ..recipients.add(toEmail)
        ..subject = '🌿 FloraLens: $type detected — $prediction'
        ..html = _buildHtml(
          username: username,
          type: type,
          prediction: prediction,
          confStr: confStr,
          dateStr: dateStr,
          detailRows: detailRows,
        );

      await send(message, smtpServer);
    } catch (_) {
      // Email failures are non-critical — app continues normally
    }
  }

  static String _buildDetailRows(
      String type, Map<String, dynamic> details) {
    if (type == 'Medicinal Plant') {
      return '''
        <tr><td style="padding:8px;color:#8FB88F;width:35%"><b>Scientific Name</b></td>
            <td style="padding:8px;color:#F0FFF0">${details['scientific'] ?? 'N/A'}</td></tr>
        <tr style="background:#162016">
            <td style="padding:8px;color:#8FB88F"><b>Uses</b></td>
            <td style="padding:8px;color:#F0FFF0">${details['uses'] ?? 'N/A'}</td></tr>
        <tr><td style="padding:8px;color:#8FB88F"><b>How to Use</b></td>
            <td style="padding:8px;color:#F0FFF0">${details['howToUse'] ?? 'N/A'}</td></tr>
        <tr style="background:#162016">
            <td style="padding:8px;color:#8FB88F"><b>Safe Consumption</b></td>
            <td style="padding:8px;color:#F0FFF0">${details['safeConsumption'] ?? 'N/A'}</td></tr>
      ''';
    } else {
      return '''
        <tr><td style="padding:8px;color:#8FB88F;width:35%"><b>Plant</b></td>
            <td style="padding:8px;color:#F0FFF0">${details['plant'] ?? 'N/A'}</td></tr>
        <tr style="background:#162016">
            <td style="padding:8px;color:#8FB88F"><b>Symptoms</b></td>
            <td style="padding:8px;color:#F0FFF0">${details['symptoms'] ?? 'N/A'}</td></tr>
        <tr><td style="padding:8px;color:#8FB88F"><b>Treatment</b></td>
            <td style="padding:8px;color:#F0FFF0">${details['treatment'] ?? 'N/A'}</td></tr>
        <tr style="background:#162016">
            <td style="padding:8px;color:#8FB88F"><b>Prevention</b></td>
            <td style="padding:8px;color:#F0FFF0">${details['prevention'] ?? 'N/A'}</td></tr>
        <tr><td style="padding:8px;color:#8FB88F"><b>Severity</b></td>
            <td style="padding:8px;color:#FFD93D"><b>${details['severity'] ?? 'N/A'}</b></td></tr>
      ''';
    }
  }

  static String _buildHtml({
    required String username,
    required String type,
    required String prediction,
    required String confStr,
    required String dateStr,
    required String detailRows,
  }) {
    return '''
<!DOCTYPE html>
<html>
<head><meta charset="UTF-8"></head>
<body style="margin:0;padding:0;background:#0A130A;font-family:Arial,sans-serif">
  <div style="max-width:600px;margin:0 auto;padding:20px">

    <!-- Header -->
    <div style="text-align:center;padding:32px 20px 20px;background:#111C11;
                border-radius:16px 16px 0 0;border:1px solid #1E3A1E;
                border-bottom:none">
      <div style="font-size:40px;margin-bottom:8px">🌿</div>
      <h1 style="color:#39FF6A;font-size:26px;margin:0;letter-spacing:1px">FloraLens AI</h1>
      <p style="color:#8FB88F;margin:4px 0 0;font-size:13px">Your Intelligent Plant Companion</p>
    </div>

    <!-- Body -->
    <div style="background:#111C11;border:1px solid #1E3A1E;border-top:none;
                border-radius:0 0 16px 16px;padding:24px">

      <!-- Greeting -->
      <p style="color:#F0FFF0;font-size:16px;margin:0 0 20px">
        👋 Hello, <strong style="color:#39FF6A">$username</strong>!<br>
        <span style="color:#8FB88F;font-size:13px">Here is your $type detection result from $dateStr</span>
      </p>

      <!-- Result card -->
      <div style="background:#162016;border-radius:12px;padding:20px;
                  border:1px solid #1E3A1E;margin-bottom:20px;text-align:center">
        <div style="font-size:14px;color:#8FB88F;margin-bottom:4px;
                    text-transform:uppercase;letter-spacing:1px">Detected</div>
        <div style="font-size:24px;font-weight:bold;color:#39FF6A;
                    margin-bottom:8px">$prediction</div>
        <div style="display:inline-block;background:#39FF6A22;border:1px solid #39FF6A44;
                    border-radius:8px;padding:6px 16px">
          <span style="color:#FFD93D;font-weight:bold;font-size:18px">$confStr%</span>
          <span style="color:#8FB88F;font-size:12px"> confidence</span>
        </div>
      </div>

      <!-- Details table -->
      <table style="width:100%;border-collapse:collapse;border-radius:10px;
                    overflow:hidden;border:1px solid #1E3A1E">
        $detailRows
      </table>

      <!-- Disclaimer -->
      <div style="margin-top:20px;padding:14px;background:#0D1F0D;
                  border-radius:10px;border:1px solid #1E2E1E">
        <p style="color:#8FB88F;font-size:11px;margin:0;line-height:1.6">
          ⚠️ <strong>Disclaimer:</strong> This is an automated AI prediction.
          Always consult a qualified professional before making medical or
          agricultural decisions based on this result.
        </p>
      </div>

    </div>

    <!-- Footer -->
    <p style="text-align:center;color:#4A6A4A;font-size:11px;margin:16px 0 0">
      FloraLens AI — Powered by Deep Learning
    </p>
  </div>
</body>
</html>
''';
  }
}
