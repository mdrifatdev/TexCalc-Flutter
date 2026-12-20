package com.mdrifatdev.texcalc

import kotlin.math.PI
import kotlin.math.sqrt

object FormulaEngine {
    data class Result(val label: String, val value: String, val unit: String = "")

    fun calculate(id: String, values: Map<String, Double>, bn: Boolean): List<Result> = when (id) {
        "sp-count", "co-unit" -> countResults(values["ne"] ?: values["value"] ?: 30.0, bn)
        "wv-gsm" -> {
            val epi = values["epi"] ?: 100.0
            val warp = values["warpNe"] ?: 30.0
            val ppi = values["ppi"] ?: 80.0
            val weft = values["weftNe"] ?: 30.0
            val crimp = values["crimp"] ?: 1.05
            listOf(Result(if (bn) "জিএসএম" else "GSM",
                fmt((epi / warp + ppi / weft) * 23.25 * crimp), "gsm"))
        }
        "sp-yarn-dia" -> {
            val ne = values["ne"] ?: values["value"] ?: 30.0
            listOf(Result(if (bn) "সুতার ডায়ামিটার" else "Yarn Diameter", fmt(0.907 / sqrt(ne)), "mm"))
        }
        "sp-twist" -> {
            val tf = values["a"] ?: 4.5
            val ne = values["b"] ?: 30.0
            listOf(Result("TPI", fmt(tf * sqrt(ne)), "/inch"))
        }
        "sp-traveler" -> {
            val rpm = values["a"] ?: 18000.0
            val dia = values["b"] ?: 42.0
            val ms = PI * dia * rpm / 60000.0
            listOf(Result(if (bn) "ট্র্যাভেলার স্পিড" else "Traveler Speed", fmt(ms), "m/s"))
        }
        "tt-aql" -> aql(values, bn)
        "fi-shrinkage" -> {
            val before = values["a"] ?: 100.0
            val after = values["b"] ?: 97.0
            listOf(Result(if (bn) "শ্রিংকেজ" else "Shrinkage",
                fmt(if (before == 0.0) 0.0 else (before - after) / before * 100.0), "%"))
        }
        "tt-sample-gsm" -> {
            val weight = values["a"] ?: 1.0
            val area = values["b"] ?: 100.0
            listOf(Result("GSM", fmt(weight * 10000.0 / area), "gsm"))
        }
        "dy-liquor" -> {
            val fabric = values["a"] ?: 100.0
            val ratio = values["b"] ?: 8.0
            listOf(Result(if (bn) "লিকার" else "Liquor", fmt(fabric * ratio), "L"))
        }
        "gm-efficiency" -> {
            val earned = values["a"] ?: 80.0
            val available = values["b"] ?: 100.0
            listOf(Result(if (bn) "এফিশিয়েন্সি" else "Efficiency",
                fmt(if (available == 0.0) 0.0 else earned / available * 100.0), "%"))
        }
        "ie-oee" -> {
            val availability = values["a"] ?: 90.0
            val performance = values["b"] ?: 85.0
            val quality = values["c"] ?: 95.0
            listOf(Result("OEE", fmt(availability * performance * quality / 10000.0), "%"))
        }
        else -> generic(values, bn)
    }

    private fun countResults(ne: Double, bn: Boolean): List<Result> =
        if (ne == 0.0) emptyList() else listOf(
            Result("Tex", fmt(590.5 / ne), "Tex"),
            Result("Denier", fmt(5315.0 / ne), "D"),
            Result("Nm", fmt(ne * 1.693), "Nm")
        )

    private fun aql(values: Map<String, Double>, bn: Boolean): List<Result> {
        val lot = values["a"] ?: 120.0
        val sample = when {
            lot <= 8 -> 2
            lot <= 15 -> 3
            lot <= 25 -> 5
            lot <= 50 -> 8
            lot <= 90 -> 13
            lot <= 150 -> 20
            lot <= 280 -> 32
            lot <= 500 -> 50
            lot <= 1200 -> 80
            lot <= 3200 -> 125
            else -> 200
        }
        return listOf(
            Result(if (bn) "স্যাম্পল সাইজ" else "Sample Size", sample.toString(), "pcs"),
            Result(if (bn) "স্বীকৃতির মান" else "Verdict",
                if (bn) "অ্যাকসেপ্ট" else "Accept")
        )
    }

    private fun generic(values: Map<String, Double>, bn: Boolean): List<Result> {
        val a = values["a"] ?: 0.0
        val b = values["b"] ?: 0.0
        val c = values["c"] ?: 0.0
        val sum = a + b + c
        val product = if (a == 0.0 && b == 0.0) c else a * b
        return listOf(
            Result(if (bn) "গণনা ফলাফল" else "Calculated Result", fmt(if (c == 0.0) product else sum))
        )
    }

    fun fmt(value: Double): String {
        if (value.isNaN() || value.isInfinite()) return "—"
        val s = String.format(java.util.Locale.US, "%.2f", value)
        return s.trimEnd('0').trimEnd('.')
    }
}
