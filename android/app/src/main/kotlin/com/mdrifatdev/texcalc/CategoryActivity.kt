package com.mdrifatdev.texcalc

import android.app.Activity
import android.content.Intent
import android.graphics.Typeface
import android.os.Bundle
import android.view.Gravity
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.content.ContextCompat
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView

class CategoryActivity : Activity() {
    override fun onCreate(saved: Bundle?) {
        super.onCreate(saved)
        val categoryId = intent.getStringExtra("category") ?: ""
        val isBn = getSharedPreferences("texcalc", MODE_PRIVATE).getString("lang", "bn") == "bn"
        val category = Registry.categories.firstOrNull { it.id == categoryId }
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(16), dp(16), dp(16), dp(16))
            setBackgroundColor(ContextCompat.getColor(context, R.color.app_background))
        }
        layout.addView(TextView(this).apply {
            text = category?.let { if (isBn) it.titleBn else it.titleEn } ?: "Category"
            textSize = 20f
            setTypeface(typeface, Typeface.BOLD)
            setTextColor(0xFFEFF3FF.toInt())
        })
        val list = RecyclerView(this).apply { layoutManager = LinearLayoutManager(context) }
        val items = Registry.calculators.filter { it.category == categoryId }
        list.adapter = CalculatorAdapter(items, isBn, emptySet(),
            onFavorite = {},
            onOpen = {
                startActivity(Intent(this@CategoryActivity, CalculatorActivity::class.java).apply {
                    putExtra("calculator", it.id)
                })
            })
        layout.addView(list, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f).apply {
            topMargin = dp(12)
        })
        setContentView(layout)
    }
}
