package com.elohims.goodandevil.updater;

import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;

import androidx.core.content.FileProvider;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;

import java.io.File;
import java.io.IOException;
import java.util.Collections;
import java.util.List;

/**
 * Small Godot Android plugin that hands a verified APK to Android's package
 * installer. Android remains responsible for signature and install approval.
 */
public final class GoodAndEvilUpdaterPlugin extends GodotPlugin {
    public GoodAndEvilUpdaterPlugin(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "GoodAndEvilUpdater";
    }

    @Override
    public List<String> getPluginMethods() {
        return Collections.unmodifiableList(java.util.Arrays.asList(
                "canInstallPackages",
                "openInstallPermissionSettings",
                "installApk"
        ));
    }

    @UsedByGodot
    public boolean canInstallPackages() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return true;
        }
        return getActivity() != null
                && getActivity().getPackageManager().canRequestPackageInstalls();
    }

    @UsedByGodot
    public boolean openInstallPermissionSettings() {
        if (getActivity() == null) {
            return false;
        }
        try {
            Intent intent = new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:" + getActivity().getPackageName()));
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getActivity().startActivity(intent);
            return true;
        } catch (Exception exception) {
            return false;
        }
    }

    @UsedByGodot
    public boolean installApk(String apkPath) {
        if (getActivity() == null || apkPath == null || apkPath.trim().isEmpty()) {
            return false;
        }
        try {
            File apk = new File(apkPath).getCanonicalFile();
            if (!apk.isFile() || !apk.getName().toLowerCase().endsWith(".apk")) {
                return false;
            }
            Uri apkUri = FileProvider.getUriForFile(
                    getActivity(),
                    getActivity().getPackageName() + ".fileprovider",
                    apk
            );
            Intent intent = new Intent(Intent.ACTION_INSTALL_PACKAGE);
            intent.setData(apkUri);
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getActivity().startActivity(intent);
            return true;
        } catch (IOException | IllegalArgumentException | SecurityException exception) {
            return false;
        } catch (Exception exception) {
            return false;
        }
    }
}
