set root [file normalize [file join [file dirname [info script]] ..]]
open_project [file join $root gowin graphics.gprj]
set_option -top_module top
run all
exit
