package com.mdrifatdev.texcalc

import android.app.Activity
import android.content.Intent
import android.graphics.Typeface
import android.os.Bundle
import android.text.Editable
import android.text.TextWatcher
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.*
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.content.ContextCompat
import androidx.recyclerview.widget.LinearLayoutManager
import androidx.recyclerview.widget.RecyclerView

class MainActivity : Activity() {
    private val prefs by lazy { getSharedPreferences("texcalc", MODE_PRIVATE) }
    private var isBangla = true
    private var selectedTab = 0
    private lateinit var container: LinearLayout
    private lateinit var searchInput: EditText
    private lateinit var content: RecyclerView
    private val favoriteIds get() =
        prefs.getStringSet("favorites", emptySet())?.toSet().orEmpty()

    override fun onCreate(saved: Bundle?) {
        super.onCreate(saved)
        isBangla = prefs.getString("lang", "bn") == "bn"
        setTheme(R.style.AppTheme)
        AppCompatDelegate.setDefaultNightMode(
            if (prefs.getString("theme", "dark") == "dark")
                AppCompatDelegate.MODE_NIGHT_YES else AppCompatDelegate.MODE_NIGHT_NO
        )
        container = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(16), dp(12), dp(16), dp(12))
            setBackgroundColor(ContextCompat.getColor(context, R.color.app_background))
        }
        setContentView(container)
        buildHeader()
        searchInput = EditText(this).apply {
            hint = if (isBangla) "ক্যালকুলেটর খুঁজুন…" else "Search calculators…"
            setHintTextColor(0xFF8A93A4.toInt())
            setTextColor(0xFFEFF3FF.toInt())
            setPadding(dp(16), dp(12), dp(16), dp(12))
            background = roundedDrawable(0xFF1E2635.toInt(), dp(14))
            addTextChangedListener(object : TextWatcher {
                override fun afterTextChanged(s: Editable?) { showSearch(s?.toString().orEmpty()) }
                override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
                override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {}
            })
        }
        container.addView(searchInput, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT).apply {
            topMargin = dp(12)
        })
        content = RecyclerView(this).apply {
            layoutManager = LinearLayoutManager(context)
        }
        container.addView(content, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f).apply {
            topMargin = dp(12)
        })
        buildBottomNav()
        showHome()
    }

    private fun buildHeader() {
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        row.addView(TextView(this).apply {
            text = "TexCalc"
            textSize = 21f
            setTypeface(typeface, Typeface.BOLD)
            setTextColor(0xFFEFF3FF.toInt())
        }, LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f))
        row.addView(Button(this).apply {
            text = if (isBangla) "EN" else "বাং"
            setOnClickListener {
                isBangla = !isBangla
                prefs.edit().putString("lang", if (isBangla) "bn" else "en").apply()
                recreate()
            }
        })
        row.addView(Button(this).apply {
            text = "☾"
            setOnClickListener {
                val dark = prefs.getString("theme", "dark") != "dark"
                prefs.edit().putString("theme", if (dark) "dark" else "light").apply()
                recreate()
            }
        }, LinearLayout.LayoutParams(dp(48), dp(48)).apply { leftMargin = dp(8) })
        container.addView(row)
    }

    private fun buildBottomNav() {
        val nav = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(dp(4), dp(4), dp(4), dp(4))
            background = roundedDrawable(0xFF1A2230.toInt(), dp(22))
            gravity = Gravity.CENTER
        }
        val labels = if (isBangla)
            listOf("হোম", "প্রিয়", "ইতিহাস", "খুঁজুন")
        else listOf("Home", "Favourites", "History", "Search")
        labels.forEachIndexed { index, label ->
            nav.addView(Button(this).apply {
                text = label
                setTextColor(if (selectedTab == index) 0xFF0D62F2.toInt() else 0xFFAAB3C2.toInt())
                setOnClickListener {
                    selectedTab = index
                    searchInput.visibility = if (index == 3) View.VISIBLE else View.GONE
                    when (index) {
                        0 -> showHome()
                        1 -> showFavorites()
                        2 -> showHistory()
                        3 -> showSearch("")
                    }
                }
            }, LinearLayout.LayoutParams(0, dp(48), 1f))
        }
        container.addView(nav, LinearLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT))
    }

    private fun showHome() {
        val cards = Registry.categories.map { category ->
            val name = category.title(isBangla)
            name to View.OnClickListener {
                startActivity(Intent(this, CategoryActivity::class.java).apply {
                    putExtra("category", category.id)
                })
            }
        }
        content.adapter = SimpleAdapter(cards)
    }

    private fun showSearch(query: String) {
        val q = query.trim()
        val results = Registry.calculators.filter {
            val title = it.title(isBangla)
            q.isEmpty() || title.contains(q, ignoreCase = true) ||
                it.titleEn.contains(q, ignoreCase = true)
        }
        content.adapter = CalculatorAdapter(results, isBangla, favoriteIds,
            onFavorite = { toggleFavorite(it) },
            onOpen = { openCalculator(it.id) })
    }

    private fun showFavorites() {
        val ids = favoriteIds
        val items = Registry.calculators.filter { ids.contains(it.id) }
        content.adapter = CalculatorAdapter(items, isBangla, ids,
            onFavorite = { toggleFavorite(it) },
            onOpen = { openCalculator(it.id) })
    }

    private fun showHistory() {
        val raw = prefs.getString("history", "") ?: ""
        val entries = raw.split('\n').filter { it.isNotBlank() }.map {
            val parts = it.split("|", limit = 3)
            Triple(parts.getOrElse(0) { "" }, parts.getOrElse(1) { "" }, parts.getOrElse(2) { "" })
        }
        content.adapter = HistoryAdapter(entries) { id -> openCalculator(id) }
    }

    private fun toggleFavorite(id: String) {
        val set = favoriteIds.toMutableSet()
        if (!set.add(id)) set.remove(id)
        prefs.edit().putStringSet("favorites", set).apply()
        when (selectedTab) {
            0 -> showHome()
            1 -> showFavorites()
            3 -> showSearch(searchInput.text.toString())
        }
    }

    private fun openCalculator(id: String) {
        startActivity(Intent(this, CalculatorActivity::class.java).apply {
            putExtra("calculator", id)
        })
    }

    private inner class SimpleAdapter(
        private val items: List<Pair<String, View.OnClickListener>>
    ) : RecyclerView.Adapter<CategoryViewHolder>() {
        override fun onCreateViewHolder(parent: ViewGroup, viewType: Int) =
            CategoryViewHolder(TextView(parent.context).apply {
                setPadding(dp(18), dp(18), dp(18), dp(18))
                textSize = 17f
                setTextColor(0xFFEFF3FF.toInt())
                background = roundedDrawable(0xFF1A2230.toInt(), dp(14))
            })
        override fun getItemCount() = items.size
        override fun onBindViewHolder(holder: CategoryViewHolder, position: Int) {
            holder.text.text = items[position].first
            holder.text.setOnClickListener(items[position].second)
            holder.text.layoutParams = RecyclerView.LayoutParams(
                RecyclerView.LayoutParams.MATCH_PARENT,
                RecyclerView.LayoutParams.WRAP_CONTENT
            ).apply { bottomMargin = dp(8) }
        }
    }

    private class CategoryViewHolder(val text: TextView) : RecyclerView.ViewHolder(text)
}
