package com.workflowtamizha.tamizhatasks
import android.app.Activity
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.widget.*
// Tamizha Tasks Android — original free task manager. No login, no payments, data on device.
class MainActivity : Activity() {
    private val tasks = mutableListOf<Pair<String,Boolean>>()
    private lateinit var listBox: LinearLayout
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState); load()
        val root = LinearLayout(this).apply { orientation=LinearLayout.VERTICAL; setPadding(56,72,56,56)
            background=GradientDrawable(GradientDrawable.Orientation.TL_BR,intArrayOf(Color.rgb(85,70,200),Color.rgb(150,60,190),Color.rgb(255,140,60))) }
        val scroll=ScrollView(this); scroll.addView(root); setContentView(scroll)
        root.addView(TextView(this).apply{ text="✓ Tamizha Tasks"; textSize=32f; setTextColor(Color.WHITE) })
        root.addView(TextView(this).apply{ text="Colourful daily planning • Free • No login"; textSize=15f; setTextColor(Color.rgb(235,230,255)); setPadding(0,8,0,28) })
        val input=EditText(this).apply{ hint="New task…"; setTextColor(Color.DKGRAY); setHintTextColor(Color.GRAY)
            background=GradientDrawable().apply{ setColor(Color.WHITE); cornerRadius=36f }; setPadding(36,28,36,28) }
        root.addView(input)
        root.addView(Button(this).apply{ text="+ Add Task"; setTextColor(Color.WHITE); textSize=17f
            background=GradientDrawable(GradientDrawable.Orientation.LEFT_RIGHT,intArrayOf(Color.rgb(255,165,45),Color.rgb(255,90,120))).apply{cornerRadius=40f}
            setOnClickListener{ val t=input.text.toString().trim(); if(t.isNotEmpty()){ tasks.add(0,t to false); input.text.clear(); save(); render() } } })
        listBox=LinearLayout(this).apply{orientation=LinearLayout.VERTICAL}; root.addView(listBox); render()
    }
    private fun render(){ listBox.removeAllViews()
        if(tasks.isEmpty()) listBox.addView(TextView(this).apply{text="No tasks yet — add your first one ✨"; setTextColor(Color.WHITE); textSize=16f; setPadding(0,32,0,0)})
        tasks.forEachIndexed{i,(title,done)->
            val row=LinearLayout(this).apply{orientation=LinearLayout.HORIZONTAL; setPadding(28,24,28,24)
                background=GradientDrawable().apply{setColor(Color.argb(235,255,255,255)); cornerRadius=36f}
                layoutParams=LinearLayout.LayoutParams(-1,-2).apply{topMargin=22}}
            row.addView(CheckBox(this).apply{isChecked=done; setOnCheckedChangeListener{_,c-> tasks[i]=title to c; save(); render()}})
            row.addView(TextView(this).apply{text=title; textSize=18f; setTextColor(if(done) Color.GRAY else Color.rgb(45,40,90))
                paintFlags=if(done) paintFlags or android.graphics.Paint.STRIKE_THRU_TEXT_FLAG else paintFlags
                layoutParams=LinearLayout.LayoutParams(0,-2,1f)})
            row.addView(Button(this).apply{text="🗑"; setOnClickListener{tasks.removeAt(i); save(); render()}})
            listBox.addView(row) } }
    private fun save(){ getSharedPreferences("tasks",MODE_PRIVATE).edit().putString("data",tasks.joinToString("\n"){"${if(it.second)1 else 0}|${it.first}"}).apply() }
    private fun load(){ val s=getSharedPreferences("tasks",MODE_PRIVATE).getString("data","")?:""
        s.lines().filter{it.contains("|")}.forEach{ tasks.add(it.substringAfter("|") to it.startsWith("1|")) } }
}
