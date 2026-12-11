package com.elohims.goodandevil.updater;

import android.app.Activity;
import android.content.Intent;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import androidx.core.content.FileProvider;
import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;
import java.io.File;
import java.security.MessageDigest;

public final class GoodAndEvilAndroidUpdater extends GodotPlugin {
    private static final String AUTHORITY_SUFFIX = ".updates.provider";

    public GoodAndEvilAndroidUpdater(Godot godot) { super(godot); }

    @Override public String getPluginName() { return "GoodAndEvilAndroidUpdater"; }

    @UsedByGodot
    public int get_version_code() {
        try {
            Activity a = getActivity();
            PackageInfo p;
            if (Build.VERSION.SDK_INT >= 33) {
                p = a.getPackageManager().getPackageInfo(a.getPackageName(), PackageManager.PackageInfoFlags.of(0));
            } else {
                p = a.getPackageManager().getPackageInfo(a.getPackageName(), 0);
            }
            return (int) (Build.VERSION.SDK_INT >= 28 ? p.getLongVersionCode() : p.versionCode);
        } catch (Exception e) { return 0; }
    }

    @UsedByGodot
    public String get_signing_cert_sha256() {
        try {
            Activity a = getActivity();
            int signingFlags = Build.VERSION.SDK_INT >= 28
                ? PackageManager.GET_SIGNING_CERTIFICATES : PackageManager.GET_SIGNATURES;
            PackageInfo p;
            if (Build.VERSION.SDK_INT >= 33) {
                p = a.getPackageManager().getPackageInfo(a.getPackageName(), PackageManager.PackageInfoFlags.of(signingFlags));
            } else {
                p = a.getPackageManager().getPackageInfo(a.getPackageName(), signingFlags);
            }
            android.content.pm.Signature[] signatures =
                Build.VERSION.SDK_INT >= 28 && p.signingInfo != null
                    ? p.signingInfo.getApkContentsSigners()
                    : p.signatures;
            if (signatures == null || signatures.length == 0) return "";
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(signatures[0].toByteArray());
            StringBuilder out = new StringBuilder();
            for (byte b : digest) out.append(String.format(java.util.Locale.ROOT, "%02x", b & 255));
            return out.toString();
        } catch (Exception e) { return ""; }
    }

    @UsedByGodot
    public String get_apk_package_name(String absolutePath) {
        PackageInfo info = getArchiveInfo(absolutePath);
        return info == null ? "" : info.packageName;
    }

    @UsedByGodot
    public int get_apk_version_code(String absolutePath) {
        PackageInfo info = getArchiveInfo(absolutePath);
        if (info == null) return 0;
        return (int) (Build.VERSION.SDK_INT >= 28 ? info.getLongVersionCode() : info.versionCode);
    }

    @UsedByGodot
    public String get_apk_signing_cert_sha256(String absolutePath) {
        PackageInfo info = getArchiveInfo(absolutePath);
        if (info == null) return "";
        android.content.pm.Signature[] signatures =
            Build.VERSION.SDK_INT >= 28 && info.signingInfo != null
                ? info.signingInfo.getApkContentsSigners()
                : info.signatures;
        return certificateSha256(signatures);
    }

    private PackageInfo getArchiveInfo(String absolutePath) {
        try {
            Activity a = getActivity();
            int flags = Build.VERSION.SDK_INT >= 28
                ? PackageManager.GET_SIGNING_CERTIFICATES : PackageManager.GET_SIGNATURES;
            if (Build.VERSION.SDK_INT >= 33) {
                return a.getPackageManager().getPackageArchiveInfo(absolutePath, PackageManager.PackageInfoFlags.of(flags));
            }
            return a.getPackageManager().getPackageArchiveInfo(absolutePath, flags);
        } catch (Exception e) {
            return null;
        }
    }

    private String certificateSha256(android.content.pm.Signature[] signatures) {
        try {
            if (signatures == null || signatures.length == 0) return "";
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(signatures[0].toByteArray());
            StringBuilder out = new StringBuilder();
            for (byte b : digest) out.append(String.format(java.util.Locale.ROOT, "%02x", b & 255));
            return out.toString();
        } catch (Exception e) {
            return "";
        }
    }

    @UsedByGodot
    public boolean can_install_packages() {
        return Build.VERSION.SDK_INT < 26 || getActivity().getPackageManager().canRequestPackageInstalls();
    }

    @UsedByGodot
    public void open_unknown_source_settings() {
        runOnUiThread(() -> {
            Activity a = getActivity();
            if (a == null) return;
            Intent i = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:" + a.getPackageName()));
            i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            a.startActivity(i);
        });
    }

    @UsedByGodot
    public boolean install_apk(String absolutePath) {
        File apk = new File(absolutePath);
        if (!apk.isFile() || !apk.canRead()) return false;
        runOnUiThread(() -> {
            Activity a = getActivity();
            if (a == null) return;
            try {
                Uri uri = FileProvider.getUriForFile(a, a.getPackageName() + AUTHORITY_SUFFIX, apk);
                Intent i = new Intent(Intent.ACTION_INSTALL_PACKAGE);
                i.setData(uri);
                i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION | Intent.FLAG_ACTIVITY_NEW_TASK);
                a.startActivity(i);
            } catch (Exception e) {
                android.util.Log.e(getPluginName(), "Unable to open Android package installer", e);
            }
        });
        return true;
    }
}
