package com.mdrifatdev.texcalc

import android.content.Context
import android.graphics.drawable.GradientDrawable
import android.view.View
import android.view.ViewGroup
import android.widget.TextView
import androidx.recyclerview.widget.RecyclerView

fun Context.dp(value: Int) = (value * resources.displayMetrics.density).toInt()

fun roundedDrawable(color: Int, radius: Int): GradientDrawable =
    GradientDrawable().apply {
        shape = GradientDrawable.RECTANGLE
        setColor(color)
        cornerRadius = radius.toFloat()
    }

class CalculatorAdapter(
    private val items: List<CalculatorDef>,
    private val isBangla: Boolean,
    private val favorites: Set<String>,
    private val onFavorite: (String) -> Unit,
    private val onOpen: (CalculatorDef) -> Unit
) : RecyclerView.Adapter<CalculatorAdapter.Holder>() {
    class Holder(val view: TextView) : RecyclerView.ViewHolder(view)

    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): Holder =
        Holder(TextView(parent.context).apply {
            setPadding(parent.context.dp(18), parent.context.dp(16), parent.context.dp(18), parent.context.dp(16))
            textSize = 16f
            setTextColor(0xFFEFF3FF.toInt())
            background = roundedDrawable(0xFF1A2230.toInt(), parent.context.dp(14))
        })

    override fun getItemCount() = items.size
    override fun onBindViewHolder(holder: Holder, position: Int) {
        val item = items[position]
        holder.view.text = item.title(isBangla) + if (favorites.contains(item.id)) "  ★" else ""
        holder.view.setOnClickListener { onOpen(item) }
        holder.view.layoutParams = RecyclerView.LayoutParams(
            RecyclerView.LayoutParams.MATCH_PARENT,
            RecyclerView.LayoutParams.WRAP_CONTENT
        ).apply { bottomMargin = holder.view.context.dp(8) }
    }
}

class HistoryAdapter(
    private val items: List<Triple<String, String, String>>,
    private val onOpen: (String) -> Unit
) : RecyclerView.Adapter<HistoryAdapter.Holder>() {
    class Holder(val view: TextView) : RecyclerView.ViewHolder(view)
    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int) =
        Holder(TextView(parent.context).apply {
            setPadding(parent.context.dp(18), parent.context.dp(16), parent.context.dp(18), parent.context.dp(16))
            textSize = 16f
            setTextColor(0xFFEFF3FF.toInt())
            background = roundedDrawable(0xFF1A2230.toInt(), parent.context.dp(14))
        })
    override fun getItemCount() = items.size
    override fun onBindViewHolder(holder: Holder, position: Int) {
        val item = items[position]
        holder.view.text = item.second
        holder.view.setOnClickListener { onOpen(item.first) }
        holder.view.layoutParams = RecyclerView.LayoutParams(
            RecyclerView.LayoutParams.MATCH_PARENT,
            RecyclerView.LayoutParams.WRAP_CONTENT
        ).apply { bottomMargin = holder.view.context.dp(8) }
    }
}
