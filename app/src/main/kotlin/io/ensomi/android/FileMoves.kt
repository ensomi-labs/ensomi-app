package io.ensomi.android

import java.io.File
import java.io.IOException
import java.nio.file.Files
import java.nio.file.StandardCopyOption

/**
 * Moves [source] over [target], replacing a [target] that already exists. `File.renameTo` refuses to overwrite on
 * Windows, so a second save of the same chart, journal or model state failed there; on a POSIX filesystem this is
 * still one rename, and on Windows the replacement is a single move as well.
 */
@Throws(IOException::class)
internal fun replaceFile(source: File, target: File) {
    Files.move(source.toPath(), target.toPath(), StandardCopyOption.REPLACE_EXISTING)
}
