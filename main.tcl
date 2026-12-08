
package require Tk

# ==========================================
# MINI VISUAL TCL BUILDER - VERSION 3.2
# BLACK AND WHITE EDITION
# ==========================================

wm title . "Mini Visual Tcl Builder"
wm geometry . 1100x750
wm resizable . 0 0

. configure -bg white

# Application data
set blocks {}
set nextId 0

set dragType ""
set dragWindow ""
set dragSource ""

set movingId ""
set lastX 0
set lastY 0

set blockWidth 220
set blockHeight 65

# ==========================================
# MAIN TITLE
# ==========================================

label .heading \
    -text "Drag-and-Drop Visual Tcl Programming Environment" \
    -font {Arial 20 bold} \
    -bg white \
    -fg black

pack .heading -pady 12

# ==========================================
# MAIN CONTAINER
# ==========================================

frame .main -bg white
pack .main -fill both -expand 1 -padx 15 -pady 5

# ==========================================
# BLOCK PALETTE
# ==========================================

frame .main.palette \
    -bg white \
    -bd 2 \
    -relief solid

pack .main.palette -side left -fill y -padx 10

label .main.palette.title \
    -text "BLOCK PALETTE" \
    -font {Arial 14 bold} \
    -bg white \
    -fg black

pack .main.palette.title -pady 15

# ==========================================
# WORKSPACE
# ==========================================

frame .main.right -bg white
pack .main.right -side left -fill both -expand 1

label .main.right.title \
    -text "FREE-POSITION WORKSPACE" \
    -font {Arial 14 bold} \
    -bg white \
    -fg black

pack .main.right.title -pady 5

canvas .main.right.workspace \
    -width 820 \
    -height 390 \
    -bg white \
    -bd 2 \
    -relief solid \
    -highlightthickness 0

pack .main.right.workspace -pady 5

# ==========================================
# CONTROL BUTTONS
# ==========================================

frame .main.right.controls -bg white
pack .main.right.controls -pady 7

button .main.right.controls.remove \
    -text "Remove Last Block" \
    -command removeLast \
    -bg black \
    -fg white \
    -activebackground black \
    -activeforeground white \
    -font {Arial 10 bold} \
    -width 18 \
    -relief solid \
    -bd 1

button .main.right.controls.clear \
    -text "Clear Workspace" \
    -command clearWorkspace \
    -bg black \
    -fg white \
    -activebackground black \
    -activeforeground white \
    -font {Arial 10 bold} \
    -width 18 \
    -relief solid \
    -bd 1

pack .main.right.controls.remove -side left -padx 10
pack .main.right.controls.clear -side left -padx 10

# ==========================================
# GENERATED TCL CODE
# ==========================================

label .main.right.codeTitle \
    -text "GENERATED TCL CODE" \
    -font {Arial 13 bold} \
    -bg white \
    -fg black

pack .main.right.codeTitle -pady 4

text .main.right.output \
    -width 90 \
    -height 7 \
    -font {Consolas 11} \
    -bg white \
    -fg black \
    -insertbackground black \
    -bd 2 \
    -relief solid

pack .main.right.output -pady 5

# ==========================================
# CREATE PALETTE BLOCKS
# ==========================================

proc createPaletteBlock {name} {

    set widgetName [string tolower $name]
    set b ".main.palette.$widgetName"

    label $b \
        -text $name \
        -font {Arial 12 bold} \
        -bg white \
        -fg black \
        -width 20 \
        -height 2 \
        -relief solid \
        -bd 2 \
        -cursor hand2

    pack $b -pady 12 -padx 10

    bind $b <ButtonPress-1> \
        [list startDrag $name $b]

    bind $b <B1-Motion> \
        [list moveDrag %X %Y]

    bind $b <ButtonRelease-1> \
        [list finishDrag %X %Y]
}

createPaletteBlock PRINT
createPaletteBlock INPUT
createPaletteBlock VARIABLE

# ==========================================
# START DRAG FROM PALETTE
# ==========================================

proc startDrag {type source} {

    global dragType dragWindow dragSource

    set dragType $type
    set dragSource $source

    grab set $source

    if {[winfo exists .drag]} {
        destroy .drag
    }

    toplevel .drag
    wm overrideredirect .drag 1

    label .drag.label \
        -text $type \
        -bg white \
        -fg black \
        -font {Arial 11 bold} \
        -padx 15 \
        -pady 8 \
        -relief solid \
        -bd 2

    pack .drag.label

    set dragWindow .drag
}

# ==========================================
# MOVE DRAG INDICATOR
# ==========================================

proc moveDrag {x y} {

    global dragWindow

    if {$dragWindow ne "" &&
        [winfo exists $dragWindow]} {

        wm geometry $dragWindow \
            +[expr {$x + 5}]+[expr {$y + 5}]
    }
}

# ==========================================
# FINISH PALETTE DRAG
# ==========================================

proc finishDrag {x y} {

    global dragType dragWindow dragSource

    if {$dragSource ne ""} {
        catch {grab release $dragSource}
    }

    if {$dragWindow ne "" &&
        [winfo exists $dragWindow]} {

        destroy $dragWindow
    }

    set dragWindow ""

    set canvas ".main.right.workspace"

    set left [winfo rootx $canvas]
    set top [winfo rooty $canvas]

    set right [expr {$left + [winfo width $canvas]}]
    set bottom [expr {$top + [winfo height $canvas]}]

    if {$x >= $left && $x <= $right &&
        $y >= $top && $y <= $bottom} {

        set localX [expr {$x - $left}]
        set localY [expr {$y - $top}]

        addBlock $dragType $localX $localY
    }

    set dragType ""
    set dragSource ""
}

# ==========================================
# ADD BLOCK AT DROP POSITION
# ==========================================

proc addBlock {type x y} {

    global blocks nextId

    set x [expr {max(110, min($x, 710))}]
    set y [expr {max(35, min($y, 355))}]

    switch $type {

        PRINT {
            set item [dict create \
                id $nextId \
                type PRINT \
                x $x y $y \
                message "Hello World"]
        }

        INPUT {
            set item [dict create \
                id $nextId \
                type INPUT \
                x $x y $y \
                variable "name"]
        }

        VARIABLE {
            set item [dict create \
                id $nextId \
                type VARIABLE \
                x $x y $y \
                variable "age" \
                value "20"]
        }
    }

    lappend blocks $item
    incr nextId

    updateWorkspace
    generateCode
}

# ==========================================
# DISPLAY BLOCKS
# ==========================================

proc updateWorkspace {} {

    global blocks blockWidth blockHeight

    set c ".main.right.workspace"
    $c delete all

    foreach item $blocks {

        set id [dict get $item id]
        set type [dict get $item type]

        set x [dict get $item x]
        set y [dict get $item y]

        switch $type {

            PRINT {
                set detail [dict get $item message]
            }

            INPUT {
                set detail "Variable: [dict get $item variable]"
            }

            VARIABLE {
                set detail "[dict get $item variable] = [dict get $item value]"
            }
        }

        set tag "block$id"

        # Block background
        $c create rectangle \
            [expr {$x - $blockWidth/2}] \
            [expr {$y - $blockHeight/2}] \
            [expr {$x + $blockWidth/2}] \
            [expr {$y + $blockHeight/2}] \
            -fill white \
            -outline black \
            -width 2 \
            -tags [list $tag]

        # Block heading
        $c create text \
            $x [expr {$y - 10}] \
            -text $type \
            -fill black \
            -font {Arial 11 bold} \
            -tags [list $tag]

        # Block content
        $c create text \
            $x [expr {$y + 12}] \
            -text $detail \
            -fill black \
            -font {Arial 9} \
            -width 200 \
            -tags [list $tag]

        # Drag existing block
        $c bind $tag <ButtonPress-1> \
            [list startMove $id %x %y]

        $c bind $tag <B1-Motion> \
            [list moveBlock $id %x %y]

        # Edit existing block
        $c bind $tag <Double-Button-1> \
            [list editBlock $id]
    }
}

# ==========================================
# START MOVING EXISTING BLOCK
# ==========================================

proc startMove {id x y} {

    global movingId lastX lastY

    set movingId $id
    set lastX $x
    set lastY $y

    set c ".main.right.workspace"
    $c raise "block$id"
}

# ==========================================
# MOVE EXISTING BLOCK
# ==========================================

proc moveBlock {id x y} {

    global movingId lastX lastY blocks

    if {$movingId ne $id} {
        return
    }

    set dx [expr {$x - $lastX}]
    set dy [expr {$y - $lastY}]

    set c ".main.right.workspace"

    set coords [$c bbox "block$id"]

    if {$coords eq ""} {
        return
    }

    lassign $coords left top right bottom

    set width [winfo width $c]
    set height [winfo height $c]

    if {$left + $dx < 0} {
        set dx [expr {-$left}]
    }

    if {$top + $dy < 0} {
        set dy [expr {-$top}]
    }

    if {$right + $dx > $width} {
        set dx [expr {$width - $right}]
    }

    if {$bottom + $dy > $height} {
        set dy [expr {$height - $bottom}]
    }

    $c move "block$id" $dx $dy

    set lastX $x
    set lastY $y

    # Update stored coordinates
    for {set i 0} {$i < [llength $blocks]} {incr i} {

        set item [lindex $blocks $i]

        if {[dict get $item id] eq $id} {

            dict incr item x $dx
            dict incr item y $dy

            lset blocks $i $item
            break
        }
    }

    # Update generated code
    generateCode
}

# ==========================================
# EDIT BLOCK PROPERTIES
# ==========================================

proc editBlock {id} {

    global blocks

    set index -1

    for {set i 0} {$i < [llength $blocks]} {incr i} {

        if {[dict get [lindex $blocks $i] id] eq $id} {
            set index $i
            break
        }
    }

    if {$index < 0} {
        return
    }

    set item [lindex $blocks $index]
    set type [dict get $item type]

    if {[winfo exists .editor]} {
        destroy .editor
    }

    toplevel .editor
    wm title .editor "Edit $type Block"
    wm geometry .editor 350x230
    wm resizable .editor 0 0
    .editor configure -bg white

    label .editor.title \
        -text "Edit $type Block" \
        -font {Arial 14 bold} \
        -bg white \
        -fg black

    pack .editor.title -pady 10

    if {$type eq "PRINT"} {

        label .editor.label1 \
            -text "Message:" \
            -bg white -fg black

        entry .editor.entry1 \
            -width 35 \
            -bg white -fg black \
            -insertbackground black

        .editor.entry1 insert 0 [dict get $item message]

        pack .editor.label1
        pack .editor.entry1 -pady 5

    } elseif {$type eq "INPUT"} {

        label .editor.label1 \
            -text "Variable name:" \
            -bg white -fg black

        entry .editor.entry1 \
            -width 35 \
            -bg white -fg black \
            -insertbackground black

        .editor.entry1 insert 0 [dict get $item variable]

        pack .editor.label1
        pack .editor.entry1 -pady 5

    } else {

        label .editor.label1 \
            -text "Variable name:" \
            -bg white -fg black

        entry .editor.entry1 \
            -width 35 \
            -bg white -fg black \
            -insertbackground black

        .editor.entry1 insert 0 [dict get $item variable]

        pack .editor.label1
        pack .editor.entry1 -pady 5

        label .editor.label2 \
            -text "Value:" \
            -bg white -fg black

        entry .editor.entry2 \
            -width 35 \
            -bg white -fg black \
            -insertbackground black

        .editor.entry2 insert 0 [dict get $item value]

        pack .editor.label2
        pack .editor.entry2 -pady 5
    }

    button .editor.save \
        -text "Save Changes" \
        -command [list saveEdit $index $type] \
        -bg black \
        -fg white \
        -activebackground black \
        -activeforeground white

    pack .editor.save -pady 12
}

# ==========================================
# SAVE EDITED BLOCK
# ==========================================

proc saveEdit {index type} {

    global blocks

    set item [lindex $blocks $index]

    if {$type eq "PRINT"} {

        set message [.editor.entry1 get]
        dict set item message $message

    } elseif {$type eq "INPUT"} {

        set variable [.editor.entry1 get]

        if {![regexp {^[a-zA-Z_][a-zA-Z0-9_]*$} $variable]} {
            tk_messageBox -icon error \
                -message "Enter a valid variable name."
            return
        }

        dict set item variable $variable

    } else {

        set variable [.editor.entry1 get]
        set value [.editor.entry2 get]

        if {![regexp {^[a-zA-Z_][a-zA-Z0-9_]*$} $variable]} {
            tk_messageBox -icon error \
                -message "Enter a valid variable name."
            return
        }

        dict set item variable $variable
        dict set item value $value
    }

    lset blocks $index $item

    destroy .editor

    updateWorkspace
    generateCode
}

# ==========================================
# SORT BLOCKS BY POSITION
# ==========================================

proc compareBlocksByPosition {a b} {

    set y1 [dict get $a y]
    set y2 [dict get $b y]

    if {$y1 < $y2} {
        return -1
    }

    if {$y1 > $y2} {
        return 1
    }

    set x1 [dict get $a x]
    set x2 [dict get $b x]

    if {$x1 < $x2} {
        return -1
    }

    if {$x1 > $x2} {
        return 1
    }

    return 0
}

# ==========================================
# GENERATE TCL CODE
# ==========================================

proc generateCode {} {

    global blocks

    set code ""

    set sortedBlocks [lsort \
        -command compareBlocksByPosition $blocks]

    foreach item $sortedBlocks {

        set type [dict get $item type]

        switch $type {

            PRINT {
                set message [dict get $item message]
                append code "puts [list $message]\n"
            }

            INPUT {
                set variable [dict get $item variable]

                append code "puts [list "Enter $variable:"]\n"
                append code "gets stdin $variable\n"
            }

            VARIABLE {
                set variable [dict get $item variable]
                set value [dict get $item value]

                append code "set $variable [list $value]\n"
            }
        }
    }

    .main.right.output delete 1.0 end
    .main.right.output insert end $code
}

# ==========================================
# REMOVE LAST BLOCK
# ==========================================

proc removeLast {} {

    global blocks

    if {[llength $blocks] > 0} {

        set blocks [lrange $blocks 0 end-1]

        updateWorkspace
        generateCode
    }
}

# ==========================================
# CLEAR WORKSPACE
# ==========================================

proc clearWorkspace {} {

    global blocks movingId

    set blocks {}
    set movingId ""

    updateWorkspace
    generateCode
}

# ==========================================
# INITIALIZE APPLICATION
# ==========================================

generateCode
