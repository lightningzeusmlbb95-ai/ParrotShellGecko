package com.parrotshell.gecko.profile

data class SpoofProfile(val name: String, val userAgent: String)

object ProfileManager {
    val profiles = listOf(
        SpoofProfile("Desktop-Win-FF", "Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:133.0) Gecko/20100101 Firefox/133.0"),
        SpoofProfile("Mobile-Android", "Mozilla/5.0 (Android 15; Mobile; rv:133.0) Gecko/133.0 Firefox/133.0"),
        SpoofProfile("Desktop-Mac-Ch", "Mozilla/5.0 (Macintosh; Intel Mac OS X 14_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36")
    )
    private var idx = 0
    fun current(): SpoofProfile = profiles[idx]
    fun cycle(): SpoofProfile { idx = (idx + 1) % profiles.size; return current() }
}
