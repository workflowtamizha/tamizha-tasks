package com.workflowtamizha.tamizhatasks

import android.app.Activity
import android.content.res.ColorStateList
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.graphics.drawable.ClipDrawable
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.LayerDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.view.inputmethod.EditorInfo
import android.widget.Button
import android.widget.CheckBox
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.ProgressBar
import android.widget.ScrollView
import android.widget.TextView

// Tamizha Tasks Android — original free task manager. No login, no payments, data on device.
// Visual identity matches the iOS app: violet → magenta → amber aurora gradient,
// frosted-glass cards, gradient actions and colourful priority-style accents.
class MainActivity : Activity() {

    private val tasks = mutableListOf<Pair<String, Boolean>>()
    private lateinit var listBox: LinearLayout
    private lateinit var progressText: TextView
    private lateinit var progressBar: ProgressBar
    private lateinit var countsText: TextView

    // Original accent palette, cycled across task cards.
    private val accents = intArrayOf(
        Color.rgb(255, 107, 107), // coral
        Color.rgb(255, 170, 46),  // amber
        Color.rgb(20, 184, 166),  // teal
        Color.rgb(56, 189, 248),  // sky
        Color.rgb(217, 70, 239)   // magenta
    )
    private val ink = Color.rgb(36, 27, 77)

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()

    private fun gradient(
        colors: IntArray,
        radiusDp: Int,
        orientation: GradientDrawable.Orientation = GradientDrawable.Orientation.LEFT_RIGHT
    ): GradientDrawable = GradientDrawable(orientation, colors).apply {
        cornerRadius = dp(radiusDp).toFloat()
    }

    private fun glass(radiusDp: Int, alpha: Int = 42): GradientDrawable =
        GradientDrawable().apply {
            setColor(Color.argb(alpha, 255, 255, 255))
            cornerRadius = dp(radiusDp).toFloat()
            setStroke(dp(1), Color.argb(110, 255, 255, 255))
        }

    private fun card(radiusDp: Int, alpha: Int = 242): GradientDrawable =
        GradientDrawable().apply {
            setColor(Color.argb(alpha, 255, 255, 255))
            cornerRadius = dp(radiusDp).toFloat()
            setStroke(dp(1), Color.argb(170, 255, 255, 255))
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        load()

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(28), dp(20), dp(28))
            background = GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                intArrayOf(
                    Color.rgb(56, 189, 248),
                    Color.rgb(108, 76, 241),
                    Color.rgb(217, 70, 239),
                    Color.rgb(255, 107, 107),
                    Color.rgb(36, 27, 77)
                )
            )
        }
        val scroll = ScrollView(this).apply { isFillViewport = true }
        scroll.addView(root)
        setContentView(scroll)

        root.addView(headerCard())
        root.addView(inputCard())
        listBox = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        root.addView(listBox)
        render()
    }

    /** Frosted-glass header with title, counts and a gradient progress bar. */
    private fun headerCard(): LinearLayout {
        val header = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(20), dp(20), dp(20), dp(20))
            background = glass(26)
            elevation = dp(10).toFloat()
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(16) }
        }

        val titleRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
        }
        titleRow.addView(TextView(this).apply {
            text = "✓"
            textSize = 24f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            background = gradient(
                intArrayOf(Color.rgb(255, 170, 46), Color.rgb(255, 107, 107), Color.rgb(217, 70, 239)),
                16,
                GradientDrawable.Orientation.TL_BR
            )
            layoutParams = LinearLayout.LayoutParams(dp(54), dp(54)).apply { rightMargin = dp(14) }
        })
        val titles = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        titles.addView(TextView(this).apply {
            text = "Tamizha Tasks"
            textSize = 27f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
        })
        titles.addView(TextView(this).apply {
            text = "Colourful daily planning • Free • No login"
            textSize = 14f
            setTextColor(Color.argb(220, 255, 255, 255))
        })
        titleRow.addView(titles)
        header.addView(titleRow)

        countsText = TextView(this).apply {
            textSize = 14f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
            setPadding(0, dp(16), 0, dp(8))
        }
        header.addView(countsText)

        progressBar = ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal).apply {
            max = 100
            // Layered track + clipped gradient fill so the bar fills by level.
            val track = GradientDrawable().apply {
                setColor(Color.argb(70, 255, 255, 255))
                cornerRadius = dp(6).toFloat()
            }
            val fill = ClipDrawable(
                gradient(
                    intArrayOf(Color.rgb(20, 184, 166), Color.rgb(56, 189, 248), Color.rgb(217, 70, 239)),
                    6
                ),
                Gravity.LEFT,
                ClipDrawable.HORIZONTAL
            )
            progressDrawable = LayerDrawable(arrayOf(track, fill)).apply {
                setId(0, android.R.id.background)
                setId(1, android.R.id.progress)
            }
            layoutParams = LinearLayout.LayoutParams(-1, dp(10))
        }
        header.addView(progressBar)

        progressText = TextView(this).apply {
            textSize = 13f
            setTextColor(Color.argb(225, 255, 255, 255))
            setPadding(0, dp(8), 0, 0)
        }
        header.addView(progressText)
        return header
    }

    /** Glass composer card: styled input plus a full-width gradient button. */
    private fun inputCard(): LinearLayout {
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(16), dp(16), dp(16), dp(16))
            background = glass(26)
            elevation = dp(10).toFloat()
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { bottomMargin = dp(6) }
        }

        val input = EditText(this).apply {
            hint = "What needs doing?"
            textSize = 17f
            setTextColor(ink)
            setHintTextColor(Color.rgb(130, 125, 165))
            background = GradientDrawable().apply {
                setColor(Color.argb(245, 255, 255, 255))
                cornerRadius = dp(18).toFloat()
                setStroke(dp(1), Color.argb(140, 217, 70, 239))
            }
            setPadding(dp(18), dp(14), dp(18), dp(14))
            imeOptions = EditorInfo.IME_ACTION_DONE
            setSingleLine(true)
        }
        box.addView(input)

        fun addTask() {
            val title = input.text.toString().trim()
            if (title.isNotEmpty()) {
                tasks.add(0, title to false)
                input.text.clear()
                save()
                render()
            }
        }

        input.setOnEditorActionListener { _, actionId, _ ->
            if (actionId == EditorInfo.IME_ACTION_DONE) {
                addTask()
                true
            } else {
                false
            }
        }

        box.addView(Button(this).apply {
            text = "+  Add Task"
            textSize = 17f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
            isAllCaps = false
            background = gradient(
                intArrayOf(Color.rgb(255, 170, 46), Color.rgb(255, 107, 107), Color.rgb(217, 70, 239)),
                20
            )
            elevation = dp(6).toFloat()
            layoutParams = LinearLayout.LayoutParams(-1, dp(54)).apply { topMargin = dp(12) }
            setOnClickListener { addTask() }
        })
        return box
    }

    private fun render() {
        val done = tasks.count { it.second }
        val open = tasks.size - done
        val percent = if (tasks.isEmpty()) 0 else (done * 100 / tasks.size)
        countsText.text = "$open open   •   $done done"
        progressBar.progress = percent
        progressText.text = when {
            tasks.isEmpty() -> "A fresh canvas — add your first task below."
            open == 0 -> "All done — nice work!  •  100% complete"
            else -> "$percent% complete — keep the momentum going."
        }

        listBox.removeAllViews()
        if (tasks.isEmpty()) {
            listBox.addView(emptyCard())
            return
        }
        tasks.forEachIndexed { index, (title, isDone) ->
            listBox.addView(taskRow(index, title, isDone))
        }
    }

    private fun emptyCard(): LinearLayout {
        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(dp(24), dp(30), dp(24), dp(30))
            background = glass(28)
            elevation = dp(8).toFloat()
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { topMargin = dp(14) }
        }
        box.addView(TextView(this).apply {
            text = "✨"
            textSize = 34f
            gravity = Gravity.CENTER
            background = gradient(
                intArrayOf(Color.rgb(108, 76, 241), Color.rgb(217, 70, 239), Color.rgb(255, 107, 107)),
                42,
                GradientDrawable.Orientation.TL_BR
            )
            layoutParams = LinearLayout.LayoutParams(dp(84), dp(84))
        })
        box.addView(TextView(this).apply {
            text = "Nothing here yet"
            textSize = 20f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
            gravity = Gravity.CENTER
            setPadding(0, dp(16), 0, dp(6))
        })
        box.addView(TextView(this).apply {
            text = "Add your first task above and start the momentum."
            textSize = 15f
            setTextColor(Color.argb(220, 255, 255, 255))
            gravity = Gravity.CENTER
        })
        return box
    }

    private fun taskRow(index: Int, title: String, done: Boolean): LinearLayout {
        val accent = if (done) Color.rgb(20, 184, 166) else accents[index % accents.size]
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(10), dp(12), dp(12), dp(12))
            background = card(22, if (done) 205 else 242)
            elevation = dp(7).toFloat()
            layoutParams = LinearLayout.LayoutParams(-1, -2).apply { topMargin = dp(12) }
        }

        // Colourful accent bar on the leading edge, like the iOS priority bar.
        row.addView(View(this).apply {
            background = gradient(
                intArrayOf(accent, Color.rgb(217, 70, 239)),
                3,
                GradientDrawable.Orientation.TOP_BOTTOM
            )
            layoutParams = LinearLayout.LayoutParams(dp(6), -1).apply {
                rightMargin = dp(10)
                topMargin = dp(4)
                bottomMargin = dp(4)
            }
        })

        row.addView(CheckBox(this).apply {
            isChecked = done
            buttonTintList = ColorStateList.valueOf(accent)
            contentDescription = if (done) "Mark as not completed" else "Mark as completed"
            setOnCheckedChangeListener { _, checked ->
                tasks[index] = title to checked
                save()
                render()
            }
        })

        row.addView(TextView(this).apply {
            text = title
            textSize = 17f
            typeface = if (done) Typeface.DEFAULT else Typeface.DEFAULT_BOLD
            setTextColor(if (done) Color.rgb(130, 125, 165) else ink)
            if (done) paintFlags = paintFlags or Paint.STRIKE_THRU_TEXT_FLAG
            setPadding(dp(4), 0, dp(8), 0)
            layoutParams = LinearLayout.LayoutParams(0, -2, 1f)
        })

        row.addView(Button(this).apply {
            text = "🗑"
            textSize = 15f
            setTextColor(Color.rgb(255, 107, 107))
            background = GradientDrawable().apply {
                setColor(Color.argb(36, 255, 107, 107))
                cornerRadius = dp(14).toFloat()
                setStroke(dp(1), Color.argb(90, 255, 107, 107))
            }
            minWidth = 0
            minimumWidth = 0
            setPadding(dp(10), dp(6), dp(10), dp(6))
            contentDescription = "Delete task"
            layoutParams = LinearLayout.LayoutParams(dp(46), dp(42))
            setOnClickListener {
                tasks.removeAt(index)
                save()
                render()
            }
        })
        return row
    }

    private fun save() {
        getSharedPreferences("tasks", MODE_PRIVATE).edit()
            .putString("data", tasks.joinToString("\n") { "${if (it.second) 1 else 0}|${it.first}" })
            .apply()
    }

    private fun load() {
        val stored = getSharedPreferences("tasks", MODE_PRIVATE).getString("data", "") ?: ""
        stored.lines().filter { it.contains("|") }.forEach {
            tasks.add(it.substringAfter("|") to it.startsWith("1|"))
        }
    }
}
