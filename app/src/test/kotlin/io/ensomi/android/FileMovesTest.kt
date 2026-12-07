package io.ensomi.android

import java.io.File
import java.nio.file.Files
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Test

class FileMovesTest {
    /**
     * The case `File.renameTo` failed on Windows: the target already exists, as it does when a chart, journal or model
     * state is saved a second time. The tmp file is gone and the target holds the new text.
     */
    @Test
    fun replacesAnExistingTarget() {
        val directory = Files.createTempDirectory("file-moves").toFile()
        try {
            val target = File(directory, "chart.osu").apply { writeText("old") }
            val temporary = File(directory, "chart.osu.tmp").apply { writeText("new") }

            replaceFile(temporary, target)

            assertEquals("new", target.readText())
            assertFalse(temporary.exists())
        } finally {
            directory.deleteRecursively()
        }
    }

    /** A target that is not there yet is created, which is the first save's case on every platform. */
    @Test
    fun createsAMissingTarget() {
        val directory = Files.createTempDirectory("file-moves").toFile()
        try {
            val target = File(directory, "journal-1.jsonl")
            val temporary = File(directory, "journal-1.jsonl.tmp").apply { writeText("first") }

            replaceFile(temporary, target)

            assertEquals("first", target.readText())
            assertFalse(temporary.exists())
        } finally {
            directory.deleteRecursively()
        }
    }
}
