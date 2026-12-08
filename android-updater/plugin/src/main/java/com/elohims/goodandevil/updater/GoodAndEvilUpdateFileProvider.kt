package com.elohims.goodandevil.updater

import androidx.core.content.FileProvider

/**
 * Dedicated provider for downloaded game updates.
 *
 * Keeping this provider class and authority separate from Godot's own
 * FileProvider avoids Android manifest-merger collisions.
 */
class GoodAndEvilUpdateFileProvider : FileProvider()
