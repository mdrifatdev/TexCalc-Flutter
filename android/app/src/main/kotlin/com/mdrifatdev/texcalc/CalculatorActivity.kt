package com.mdrifatdev.texcalc

import android.app.Activity
import android.os.Bundle
import android.text.Editable
import android.text.TextWatcher
import android.widget.*
import androidx.core.content.ContextCompat

class CalculatorActivity : Activity() {
    private val prefs by lazy { getSharedPreferences("texcalc", MODE_PRIVATE) }
    private lateinit var resultBox: LinearLayout

    override fun onCreate(saved: Bundle?) {
        super.onCreate(saved)
        val id = intent.getStringExtra("calculator") ?: ""
        val def = Registry.byId(id)
        val bn = prefs.getString("lang", "bn") == "bn"
        if (def == null) { finish(); return }

        val root = ScrollView(this)
        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(16), dp(16), dp(16), dp(16))
            setBackgroundColor(ContextCompat.getColor(context, R.color.app_background))
        }
        root.addView(layout)
        layout.addView(TextView(this).apply {
            text = def.title(bn)
            textSize = 22f
            setTextColor(0xFFEFF3FF.toInt())
        })
        layout.addView(TextView(this).apply {
            text = if (def.formula(bn).isNotBlank()) def.formula(bn) else if (bn) "সূত্র" else "Formula"
            textSize = 14f
            setTextColor(0xFFAAB3C2.toInt())
            setPadding(0, dp(8), 0, dp(12))
        })

        val inputs = if (def.inputs.isNotEmpty()) def.inputs else listOf(
            InputDef("a", "মান ১", "Value 1", "", 0.0),
            InputDef("b", "মান ২", "Value 2", "", 0.0),
            InputDef("c", "মান ৩", "Value 3", "", 0.0)
        )
        val fields = mutableMapOf<String, EditText>()
        inputs.forEach { input ->
            layout.addView(TextView(this).apply {
                text = input.label(bn) + if (input.unit.isNotBlank()) " (${input.unit})" else ""
                setTextColor(0xFFEFF3FF.toInt())
            })
            val field = EditText(this).apply {
                setText(if (input.defaultValue == 0.0) "" else input.defaultValue.toString())
                inputType = android.text.InputType.TYPE_CLASS_NUMBER or
                    android.text.InputType.TYPE_NUMBER_FLAG_DECIMAL or
                    android.text.InputType.TYPE_NUMBER_FLAG_SIGNED
                setTextColor(0xFFEFF3FF.toInt())
                setHintTextColor(0xFF8A93A4.toInt())
                setPadding(dp(14), dp(12), dp(14), dp(12))
                background = roundedDrawable(0xFF1E2635.toInt(), dp(12))
            }
            fields[input.key] = field
            layout.addView(field, LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT).apply { bottomMargin = dp(10) })
        }

        resultBox = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(16), dp(16), dp(16), dp(16))
            background = roundedDrawable(0xFF15264A.toInt(), dp(16))
        }
        layout.addView(resultBox, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            LinearLayout.LayoutParams.WRAP_CONTENT).apply { topMargin = dp(8) })

        val update = {
            val values = fields.mapValues { (_, field) ->
                field.text.toString().replace(',', '.').toDoubleOrNull() ?: 0.0
            }
            val results = FormulaEngine.calculate(id, values, bn)
            resultBox.removeAllViews()
            results.forEach { result ->
                resultBox.addView(TextView(this).apply {
                    text = "${result.label}: ${result.value} ${result.unit}"
                    textSize = 18f
                    setTextColor(0xFFEFF3FF.toInt())
                }, LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT,
                    LinearLayout.LayoutParams.WRAP_CONTENT).apply { bottomMargin = dp(6) })
            }
            val summary = results.joinToString("; ") { "${it.label}: ${it.value} ${it.unit}" }
            prefs.edit().putString("history",
                "$id|${def.title(bn)}|$summary\n" +
                    prefs.getString("history", "").orEmpty().lines().take(9).joinToString("\n")
            ).apply()
        }
        fields.values.forEach { field ->
            field.addTextChangedListener(object : TextWatcher {
                override fun afterTextChanged(s: Editable?) { update() }
                override fun beforeTextChanged(s: CharSequence?, start: Int, count: Int, after: Int) {}
                override fun onTextChanged(s: CharSequence?, start: Int, before: Int, count: Int) {}
            })
        }
        update()
        setContentView(root)
    }

    private fun CalculatorDef.formula(bn: Boolean) = if (bn) formulaBn else formulaEn
}
