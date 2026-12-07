# The plugin of the Printdeck docs site for Flight Manual (site.fm).
#
# docs/build.py writes the text of each page from the files of the
# repository into docs/PATH/index.html. This plugin makes each of those
# pages a page of Flight Manual:
#
# - The hook pages adds the pages, in the order and the groups of the
#   menu below. Each page gets its title (the h1) and its description
#   from its file. The pages of the wide display (ui/wide/) are not in
#   the menu: the Tall and Wide switch of each chapter goes to them.
# - The body of a page is the HTML of the <main> of the file, with no
#   section line and no list of the headings (the page has its own).
# - The hook nav adds the manuals and the booklets to the menu. They are
#   whole HTML files of docs/ (docs/manual/build.sh, docs/cura/build.sh),
#   copied as they are.

set MENU {
    "" "" Overview
    Hardware hardware/ "The Slate v4"
    Hardware hardware/print/ "Print the Slate v4"
    Hardware hardware/pod/ "The pod (earlier)"
    "The deck UI" ui/ "The screens"
    "The deck UI" ui/setup/ "Set up"
    "The deck UI" ui/meet/ "Meet your Printdeck"
    "The deck UI" ui/print/ "Print a part"
    "The deck UI" ui/phone/ "Your iPhone and Apple Watch"
    "The deck UI" ui/filament/ "Change the filament"
    "The deck UI" ui/move/ "Move and heat"
    "The deck UI" ui/calibrate/ "Level and calibrate"
    "The deck UI" ui/care/ "Look after the printer"
    "The deck UI" ui/problems/ "When something goes wrong"
    Software os/ "Printdeck OS"
    Software deck/ "The printdeck program"
    Software deck/klipper/ "The Klipper host"
    Software deck/printer/ "The reference printer"
    Software deck/remote/ "Remote screen and API"
    Software slicer/cura-plugin/ "The Cura plugin"
    Software slicer/adaptive-speed/ "Adaptive Speed"
    Software desktop/ "Desktop app and simulator"
    Software desktop/film/ "The film tools"
    Software apps/ "iPhone and Apple Watch"
    Software apps/relay/ "The push relay"
    Architecture architecture/ "The document"
    Architecture architecture/overview/ "1 Overview"
    Architecture architecture/identity-and-trust/ "2 Identity and trust"
    Architecture architecture/passkey-flows/ "3 Passkey flows"
    Architecture architecture/why-it-is-secure/ "4 Why it is secure"
    Architecture architecture/the-data-of-a-print/ "5 The data of a print"
    Architecture architecture/builds-from-github/ "6 Builds from GitHub"
    Architecture architecture/the-print-queue/ "7 The print queue"
    Architecture architecture/the-apps/ "8 The apps"
    Architecture architecture/updates/ "9 Updates"
    Architecture architecture/api-routes/ "A API routes"
    "Build and release" build/ "Build and release"
    Reference reference/commands/ Commands
    Reference reference/environment/ "Environment variables"
    Reference reference/files/ "Files, paths and services"
    Reference reference/hardware/ "Hardware lists"
    Project privacy/ Privacy
}
foreach ch {setup meet print phone filament move calibrate care problems} {
    lappend MENU "The deck UI" ui/wide/$ch/ wide
}

# The text of an HTML entity of a title.
proc plain {s} {
    regsub -all {<[^>]+>} $s {} s
    string map {&amp; & &lt; < &gt; > &quot; \" &#x27; ' &#39; '} $s
}

proc file_of {path} { return docs/${path}index.html }

proc pages {list} {
    foreach {group path label} $::MENU {
        set h [fm::read [file_of $path]]
        regexp {<h1>(.*?)</h1>} $h -> title
        set title [plain $title]
        set desc ""
        regexp {<meta name="description" content="([^"]*)">} $h -> desc
        set menu 1
        if {$label eq "wide"} {
            set menu 0
            set label "$title (wide)"
        }
        regexp {<main>(.*?)</main>} $h -> main
        regsub {^\s*?<p class="eyebrow">[^<]*</p>\s*} $main {} main
        regsub {<nav class="onpage">.*?</nav>} $main {} main
        # A page with h4 and no h3 (the commands) gets h3: no heading
        # skips a level.
        if {![string match *<h3* $main]} { set main [string map {<h4 <h3 </h4> </h3>} $main] }
        lappend list [dict create src "" page $path group $group label $label menu $menu \
            description [plain $desc] body [string trim $main]]
    }
    return $list
}

proc nav {page nav} {
    set root [string repeat ../ [regexp -all / [dict get $page page]]]
    set more "<details><summary>Manuals and booklets</summary>\n<ul>\n"
    foreach {path label} {manual/ "The manual" manual/wide/ "Manual, wide display" cura/ "Cura plugin booklet"} {
        append more "<li><a href=\"$root$path\">$label</a></li>\n"
    }
    append more "</ul>\n</details>\n"
    set i [string last </nav> $nav]
    if {$i < 0} { return $nav$more }
    string cat [string range $nav 0 [expr {$i - 1}]] $more [string range $nav $i end]
}
