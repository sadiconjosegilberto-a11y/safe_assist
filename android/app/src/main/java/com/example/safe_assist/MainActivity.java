package com.example.safe_assist;

import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.telephony.TelephonyManager;
import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private static final String CHANNEL_NAME = "safe_assist/comm";

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL_NAME)
            .setMethodCallHandler((call, result) -> {
                if ("openSms".equals(call.method)) {
                    String rawRecipient = call.argument("recipient");
                    String rawBody = call.argument("body");
                    String recipient = rawRecipient != null ? rawRecipient.trim() : "";
                    String body = rawBody != null ? rawBody : "";
                    openSmsConversation(recipient, body, result);
                } else {
                    result.notImplemented();
                }
            });
    }

    private void openSmsConversation(String recipient, String body, MethodChannel.Result result) {
        if (recipient.isEmpty()) {
            result.error("NO_RECIPIENT", "No phone number saved.", null);
            return;
        }

        if (!getPackageManager().hasSystemFeature(PackageManager.FEATURE_TELEPHONY)) {
            result.error("NO_TELEPHONY", "This device cannot send SMS messages.", null);
            return;
        }

        try {
            TelephonyManager tm = (TelephonyManager) getSystemService(Context.TELEPHONY_SERVICE);
            if (tm != null && tm.getSimState() == TelephonyManager.SIM_STATE_ABSENT) {
                result.error("NO_SIM", "No SIM card detected. SOS copied—use Messenger or Call.", null);
                return;
            }
        } catch (Exception ignored) {
        }

        try {
            Intent sendToIntent = new Intent(Intent.ACTION_SENDTO, Uri.parse("smsto:" + Uri.encode(recipient)));
            sendToIntent.putExtra("sms_body", body);
            sendToIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(sendToIntent);
            result.success(true);
            return;
        } catch (Exception ignored) {
        }

        try {
            Intent viewIntent = new Intent(Intent.ACTION_VIEW, Uri.parse("sms:" + Uri.encode(recipient)));
            viewIntent.putExtra("sms_body", body);
            viewIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(viewIntent);
            result.success(true);
            return;
        } catch (Exception ignored) {
        }

        result.error(
            "NO_SMS_APP",
            "No SMS Messages app enabled on this phone. SOS copied to clipboard.",
            null
        );
    }
}