package com.parrotshell.gecko.tools

import java.net.URI

object SmugMugEndpointTool {
    fun normalizeAndExtract(raw: String): String {
        val uri = runCatching { URI(raw.trim()) }.getOrNull() ?: return "Invalid URL"
        val clean = "${uri.scheme ?: "https"}://${uri.host ?: ""}${uri.path ?: ""}"
        val key = Regex("""([A-Za-z0-9_-]{6,})""").findAll(uri.path ?: "").lastOrNull()?.value ?: "none"
        return "URL: $clean\nKEY: $key"
    }
}
