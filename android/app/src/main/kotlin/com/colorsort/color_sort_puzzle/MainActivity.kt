package com.colorsortpuzzle.ballsort.challenge

import android.graphics.Color
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        window.decorView.setBackgroundColor(resolveSplashBg())
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { splashView ->
                splashView.animate()
                    .alpha(0f)
                    .setDuration(220)
                    .withEndAction { splashView.remove() }
                    .start()
            }
        }
    }

    private fun resolveSplashBg(): Int {
        val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
        val theme = prefs.getString("flutter.theme", "oceanBlue") ?: "oceanBlue"
        return when (theme) {
            "classicPurple" -> Color.parseColor("#0F0B1C")
            "oceanBlue" -> Color.parseColor("#001233")
            "candy" -> Color.parseColor("#4A1942")
            "sunset" -> Color.parseColor("#2B061E")
            "neon" -> Color.parseColor("#050505")
            "galaxy" -> Color.parseColor("#050016")
            "forest" -> Color.parseColor("#081C15")
            "fire" -> Color.parseColor("#1A0000")
            "gold" -> Color.parseColor("#1A1408")
            "crystal" -> Color.parseColor("#0B1D26")
            else -> Color.parseColor("#001233")
        }
    }
}
