package com.elohims.goodandevil.updater;

import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;

import androidx.core.content.FileProvider;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;

import java.io.File;

public final class GoodAndEvilUpdaterPlugin extends GodotPlugin {
    public GoodAndEvilUpdaterPlugin(Godot godot) {
        super(godot);
    }

    @Override
    public String getPluginName() {
        return "GoodAndEvilUpdater";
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
        if (getActivity() == null || Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return false;
        }
        try {
            Intent intent = new Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:" + getActivity().getPackageName())
            );
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getActivity().startActivity(intent);
            return true;
        } catch (Exception exception) {
            return false;
        }
    }

    @UsedByGodot
    public boolean installApk(String absolutePath) {
        if (getActivity() == null || absolutePath == null || absolutePath.isEmpty()) {
            return false;
        }
        try {
            File apk = new File(absolutePath);
            if (!apk.isFile() || !apk.canRead()) {
                return false;
            }
            Uri contentUri = FileProvider.getUriForFile(
                getActivity(),
                getActivity().getPackageName() + ".fileprovider",
                apk
            );
            Intent intent = new Intent(Intent.ACTION_VIEW);
            intent.setDataAndType(contentUri, "application/vnd.android.package-archive");
            intent.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getActivity().startActivity(intent);
            return true;
        } catch (Exception exception) {
            return false;
        }
    }
}
